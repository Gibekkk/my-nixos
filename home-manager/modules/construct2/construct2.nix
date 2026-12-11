{ config, pkgs, inputs, ... }:
let
  home = config.home.homeDirectory;
  projects = "${home}/Documents/Projects/Construct";
  upstreamPort = 50000; # Construct 2's own preview server (fixed)
  proxyPort = 50080;
in
{
  # Construct 2 (in the Bottles "Construct" bottle) previews by serving the
  # game on localhost:50000 and opening it in the browser. Under Wine its
  # built-in server never notices a client closing a connection (the socket
  # stays in CLOSE-WAIT), so every connection a browser opens and closes leaks
  # one of its few worker slots; after a few page loads Preview and Debug stay
  # blank on "loading". This proxy takes the browser's connections and sends
  # all requests to Construct 2 one at a time over a single keep-alive
  # connection, so Construct 2 only ever uses one slot.
  systemd.user.services.c2-preview-proxy = {
    Unit.Description = "Construct 2 preview proxy (localhost:${toString proxyPort} -> ${toString upstreamPort})";
    Service = {
      ExecStart = "${pkgs.python3}/bin/python3 ${./preview-proxy.py}";
      Environment = [
        "C2_UPSTREAM_PORT=${toString upstreamPort}"
        "C2_PROXY_PORT=${toString proxyPort}"
      ];
      Restart = "on-failure";
    };
    Install.WantedBy = [ "default.target" ];
  };

  # Preview/Debug links from Construct 2 go through the link router
  # (default-apps.nix); send them to the proxy instead.
  custom.linkRouter.rewrites = [
    { from = "http://localhost:${toString upstreamPort}/"; to = "http://localhost:${toString proxyPort}/"; }
    { from = "http://127.0.0.1:${toString upstreamPort}/"; to = "http://localhost:${toString proxyPort}/"; }
  ];

  # The "Construct" bottle (Bottles flatpak), applied by ../bottles/bottles.nix.
  # - Wine 11 (soda-11): Wine 9 breaks the event editor's suggestion list
  #   (unimplemented listview group messages). Wine 11 used to crash on
  #   newer kernels; the 6.12 LTS kernel (nixos/modules/kernel-lts.nix) fixes that.
  # - DXVK/VKD3D off: the Broadwell iGPU has no Vulkan 1.3; Construct 2 is GDI.
  # - gdiplus: Construct 2's UI (BCGControlBar, Office 2007 look) draws its
  #   caption/close buttons from PNGs through GDI+; with Wine's builtin GDI+
  #   they come out invisible.
  # - D: = ~/Downloads (installers), Z: = the projects folder.
  # Not declarative: the Construct 2 install itself and the Temurin JRE 8.
  custom.bottles.filesystems = [ projects ];
  custom.bottles.bottles.Construct = {
    runner = "soda-11.0-10";
    windows = "win10";
    dxvk = false;
    vkd3d = false;
    dependencies = [ "arial32" "times32" "courie32" "mono" "gecko" "gdiplus" ];
    drives = {
      d = "${home}/Downloads";
      z = projects;
    };
  };

  # Linstruct (github:Gibekkk/linstruct): native Linux editor for the same
  # .capx/.caproj projects, with a "Linstruct" menu entry. Preview and export
  # still need Construct 2 in the bottle above.
  home.packages = [ inputs.linstruct.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
