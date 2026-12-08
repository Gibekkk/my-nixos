{ pkgs, ... }:
let
  upstreamPort = 50000; # Construct 2's own preview server (fixed)
  proxyPort = 50080;
in
{
  # Construct 2 (in the Bottles "Construct" bottle) previews by serving the
  # game on localhost:50000 and opening it in the browser. Its built-in server
  # has only a few worker slots and keeps one busy per open browser
  # connection; browsers reuse connections and the preview polls every 0.5 s,
  # so the slots fill up and further requests are never answered: Preview and
  # Debug stay blank on "loading". This proxy takes the browser's connections
  # and forwards requests to Construct 2 one at a time, each on a fresh
  # connection that is closed right after, so its slots never fill.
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
}
