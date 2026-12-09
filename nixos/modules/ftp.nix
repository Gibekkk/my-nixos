{ config, lib, pkgs, ... }:
let
  cfg = config.services.ftp;

  # vsftpd FTP server whose exposure follows sshmode (off | tailscale | public),
  # including the runtime `sshmode` toggle (scripts/sshmode.sh writes the
  # current mode to /run/ftpmode and restarts/stops this service).
  #
  #   off        not running
  #   tailscale  listens only on the tailscale0 IPv4 address; plain FTP is
  #              allowed (WireGuard already encrypts the traffic), FTPS is offered
  #   public     listens on every interface; FTPS (explicit TLS) is REQUIRED so
  #              the login password never crosses the LAN in clear text
  #
  # Logins: system users listed in cfg.users, with their normal password. They
  # land in their home directory and have the same file access as over SSH.
  stateDir = "/var/lib/ftp";
  cert = "${stateDir}/cert.pem";
  key = "${stateDir}/key.pem";

  userlist = pkgs.writeText "vsftpd-userlist" (lib.concatMapStrings (u: "${u}\n") cfg.users);

  configFile = pkgs.writeText "vsftpd.conf" ''
    listen=YES
    listen_ipv6=NO
    listen_port=${toString cfg.port}
    background=NO
    anonymous_enable=NO
    local_enable=YES
    write_enable=YES
    local_umask=022
    chroot_local_user=NO
    userlist_enable=YES
    userlist_deny=NO
    userlist_file=${userlist}
    pam_service_name=vsftpd
    nopriv_user=vsftpd
    secure_chroot_dir=/var/empty
    seccomp_sandbox=NO
    syslog_enable=YES
    use_localtime=YES
    pasv_enable=YES
    pasv_min_port=${toString cfg.passivePorts.from}
    pasv_max_port=${toString cfg.passivePorts.to}
    ssl_enable=YES
    rsa_cert_file=${cert}
    rsa_private_key_file=${key}
    ssl_ciphers=HIGH
    ssl_request_cert=NO
    require_ssl_reuse=NO
    force_local_logins_ssl=NO
    force_local_data_ssl=NO
  '';

  # Self-signed certificate, generated once (clients will ask to trust it).
  mkCert = pkgs.writeShellScript "ftp-mkcert" ''
    set -eu
    if [ ! -s ${cert} ] || [ ! -s ${key} ]; then
      ${pkgs.openssl}/bin/openssl req -x509 -newkey rsa:3072 -nodes -days 3650 \
        -subj "/CN=${config.networking.hostName}" -keyout ${key} -out ${cert}
      chmod 600 ${key}
    fi
  '';

  launcher = pkgs.writeShellApplication {
    name = "ftp-launcher";
    runtimeInputs = [ pkgs.coreutils pkgs.iproute2 ];
    text = ''
      mode=""
      if [ -r /run/ftpmode ]; then mode=$(cat /run/ftpmode); fi
      if [ -z "$mode" ] && [ -r /etc/sshmode/default ]; then mode=$(cat /etc/sshmode/default); fi

      run() { exec ${pkgs.vsftpd}/sbin/vsftpd ${configFile} "$@"; }

      tailscale_ip() {
        local line kind addr
        line=$(ip -4 -o addr show dev tailscale0 2>/dev/null | head -n1) || return 0
        read -r _ _ kind addr _ <<< "$line" || true
        if [ "''${kind:-}" = inet ]; then printf '%s\n' "''${addr%%/*}"; fi
      }

      case "$mode" in
        off)
          echo "ftp: sshmode is off; not starting."
          exit 0
          ;;
        public)
          run -oforce_local_logins_ssl=YES -oforce_local_data_ssl=YES
          ;;
        tailscale)
          ip_addr=""
          for _ in $(seq 1 30); do
            ip_addr=$(tailscale_ip)
            [ -n "$ip_addr" ] && break
            sleep 2
          done
          if [ -z "$ip_addr" ]; then
            echo "ftp: tailscale0 has no IPv4 address; retrying later." >&2
            exit 1   # Restart=on-failure tries again
          fi
          run -olisten_address="$ip_addr"
          ;;
        *)
          echo "ftp: unknown mode '$mode'; refusing to start (fail closed)." >&2
          exit 0
          ;;
      esac
    '';
  };
in
{
  options.services.ftp = {
    enable = lib.mkEnableOption "an FTP server (vsftpd) whose exposure follows sshmode" // {
      default = true;
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 21;
      description = "FTP control port.";
    };

    # Above the kernel's ephemeral range (32768-60999), so opening these in
    # the firewall never exposes some other program's random listening port.
    passivePorts = {
      from = lib.mkOption { type = lib.types.port; default = 61000; };
      to = lib.mkOption { type = lib.types.port; default = 61049; };
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "gibekkk" ];
      description = "System users allowed to log in over FTP.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.vsftpd = { isSystemUser = true; group = "vsftpd"; };
    users.groups.vsftpd = { };
    security.pam.services.vsftpd = { };   # normal system password

    # Public mode needs these open; in tailscale mode nothing listens on them
    # outside tailscale0 (already trusted in tailscale.nix).
    networking.firewall.allowedTCPPorts = [ cfg.port ];
    networking.firewall.allowedTCPPortRanges = [ cfg.passivePorts ];

    systemd.services.ftp = {
      description = "FTP server (vsftpd, exposure follows sshmode)";
      after = [ "network.target" "tailscaled.service" ];
      partOf = [ "tailscaled.service" ];
      wantedBy = [ "multi-user.target" "tailscaled.service" ];
      unitConfig = {
        StartLimitIntervalSec = 300;
        StartLimitBurst = 5;
      };
      serviceConfig = {
        Type = "simple";
        StateDirectory = "ftp";
        StateDirectoryMode = "0700";
        ExecStartPre = "${mkCert}";
        ExecStart = "${launcher}/bin/ftp-launcher";
        Restart = "on-failure";
        RestartSec = 10;
      };
    };
  };
}
