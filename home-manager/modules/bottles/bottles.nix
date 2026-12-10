{ config, lib, pkgs, ... }:
let
  inherit (lib) mkOption types;
  cfg = config.custom.bottles;
  home = config.home.homeDirectory;
  dataDir = "${home}/.var/app/com.usebottles.bottles/data/bottles/bottles";

  regEntry = types.submodule {
    options = {
      key = mkOption { type = types.str; example = "HKEY_CURRENT_USER\\Software\\Wine"; };
      value = mkOption { type = types.str; };
      data = mkOption { type = types.either types.str types.int; };
      type = mkOption {
        type = types.nullOr (types.enum [ "REG_SZ" "REG_DWORD" "REG_QWORD" "REG_EXPAND_SZ" "REG_MULTI_SZ" "REG_BINARY" ]);
        default = null;
      };
    };
  };

  bottle = types.submodule {
    options = {
      runner = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "soda-11.0-10";
        description = "Runner name; installed through Bottles if missing.";
      };
      windows = mkOption {
        type = types.nullOr (types.enum [ "win10" "win81" "win8" "win7" "vista" "win2008r2" "win2008" "winxp" ]);
        default = null;
      };
      dxvk = mkOption { type = types.nullOr types.bool; default = null; };
      vkd3d = mkOption { type = types.nullOr types.bool; default = null; };
      dependencies = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Bottles dependency names (as in the Dependencies page) that must be installed.";
      };
      drives = mkOption {
        type = types.attrsOf types.str;
        default = { };
        example = { d = "/home/me/Downloads"; };
        description = "Drive letter -> host path. The path must also be in custom.bottles.filesystems (or another flatpak permission).";
      };
      registry = mkOption { type = types.listOf regEntry; default = [ ]; };
    };
  };

  spec = builtins.toJSON (lib.mapAttrs (_: b: lib.filterAttrs (_: v: v != null) b) cfg.bottles);

  # Never touch a bottle while it runs (an earlier runner switch killed a
  # running Construct 2), or while the Bottles window is open (it keeps its
  # own copy of each bottle's config and may write it back).
  apply = pkgs.writeShellApplication {
    name = "bottles-apply";
    runtimeInputs = [ pkgs.procps pkgs.gnugrep pkgs.coreutils ];
    text = ''
      busy=""
      if pgrep -f '/app/bin/bottles( |$)' >/dev/null; then
        echo "bottles-apply: the Bottles window is open; close it and run: systemctl --user restart bottles-declarative"
        exit 0
      fi
      todo=()
      names=(${lib.escapeShellArgs (lib.attrNames cfg.bottles)})
      for name in "''${names[@]}"; do
        prefix="${dataDir}/$name"
        running=no
        for p in $(pgrep -f wineserver || true); do
          if tr '\0' '\n' < "/proc/$p/environ" 2>/dev/null | grep -qxF "WINEPREFIX=$prefix"; then running=yes; fi
        done
        if [ "$running" = yes ]; then busy="$busy $name"; else todo+=("$name"); fi
      done
      [ -n "$busy" ] && echo "bottles-apply: skipped (running):$busy - restart bottles-declarative after closing them"
      [ ''${#todo[@]} -eq 0 ] && exit 0
      list=$(IFS=,; echo "''${todo[*]}")
      exec /run/current-system/sw/bin/flatpak run --command=python3 com.usebottles.bottles - \
        ${lib.escapeShellArg spec} "$list" < ${./apply.py}
    '';
  };
in
{
  options.custom.bottles = {
    bottles = mkOption {
      type = types.attrsOf bottle;
      default = { };
      description = "Declared settings for existing Bottles bottles (by bottle name).";
    };
    filesystems = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Extra host paths the Bottles flatpak may access (flatpak --filesystem syntax).";
    };
  };

  config = {
    # Let Bottles read installers from ~/Downloads (map it as a drive in the
    # bottle, e.g. D:). Without it, files outside the bottle get a mangled
    # \\?\unix path in Wine and installers fail with "file not found".
    custom.bottles.filesystems = [ "xdg-download:ro" ];
    services.flatpak.overrides."com.usebottles.bottles".Context.filesystems = cfg.filesystems;

    home.packages = lib.mkIf (cfg.bottles != { }) [ apply ];

    systemd.user.services.bottles-declarative = lib.mkIf (cfg.bottles != { }) {
      Unit = {
        Description = "Apply declared Bottles bottle settings";
        After = [ "flatpak-managed-install.service" "network-online.target" ];
        X-Restart-Triggers = [ (builtins.hashString "sha256" spec) ];
      };
      Service = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${apply}/bin/bottles-apply";
      };
      Install.WantedBy = [ "default.target" ];
    };
  };
}
