{ pkgs, ... }:
let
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
}
