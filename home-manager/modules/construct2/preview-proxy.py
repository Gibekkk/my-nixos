"""Proxy for Construct 2's preview server running under Wine.

Construct 2's built-in HTTP server (127.0.0.1:50000) never notices when a
client closes a connection: under Wine the socket stays in CLOSE-WAIT and
keeps one of its few worker slots busy forever. Every connection a browser
opens and later closes therefore leaks a slot, and after a few page loads the
server stops answering: Preview and Debug stay blank on "loading" until
Construct 2 is restarted.

This proxy accepts any number of browser connections and sends all requests
to Construct 2 one at a time over a single keep-alive connection, which it
never closes while it works, so Construct 2 only ever uses one slot. If that
connection breaks (e.g. Construct 2 was restarted) it reconnects.
"""
import http.client
import http.server
import os
import threading

UPSTREAM_HOST = "127.0.0.1"
UPSTREAM_PORT = int(os.environ.get("C2_UPSTREAM_PORT", "50000"))
LISTEN_PORT = int(os.environ.get("C2_PROXY_PORT", "50080"))
TIMEOUT = float(os.environ.get("C2_TIMEOUT", "5"))
ATTEMPTS = 2
HOP = {"connection", "keep-alive", "proxy-connection", "transfer-encoding",
       "te", "trailer", "upgrade", "host", "content-length"}

lock = threading.Lock()
upstream = None  # the single persistent connection to Construct 2


def drop_upstream():
    global upstream
    if upstream is not None:
        try:
            upstream.close()
        except OSError:
            pass
    upstream = None


def fetch(method, path, body, headers):
    """Send one request over the shared connection. Caller holds `lock`."""
    global upstream
    for _ in range(ATTEMPTS):
        if upstream is None:
            upstream = http.client.HTTPConnection(UPSTREAM_HOST, UPSTREAM_PORT, timeout=TIMEOUT)
        try:
            upstream.request(method, path, body=body, headers=headers)
            resp = upstream.getresponse()
            data = resp.read() if method != "HEAD" else b""
            if resp.will_close:
                drop_upstream()
            return resp.status, resp.reason, resp.getheaders(), data
        except (OSError, http.client.HTTPException):
            drop_upstream()
    return None


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    def handle(self):
        try:
            super().handle()
        except (BrokenPipeError, ConnectionResetError):
            pass  # browser closed the tab or gave up

    def forward(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        headers = {k: v for k, v in self.headers.items() if k.lower() not in HOP}
        headers["Host"] = f"localhost:{UPSTREAM_PORT}"
        headers["Connection"] = "keep-alive"
        with lock:
            result = fetch(self.command, self.path, body, headers)
        if result is None:
            msg = (b"Construct 2's preview server is not answering. Start a preview "
                   b"in Construct 2; if it still fails, restart Construct 2.\n")
            self.send_response(502)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Length", str(len(msg)))
            self.end_headers()
            self.wfile.write(msg)
            return
        status, reason, rheaders, data = result
        self.send_response(status, reason)
        for k, v in rheaders:
            if k.lower() not in HOP:
                self.send_header(k, v)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    do_GET = do_POST = do_HEAD = do_PUT = do_DELETE = do_OPTIONS = forward


server = http.server.ThreadingHTTPServer(("127.0.0.1", LISTEN_PORT), Handler)
server.daemon_threads = True
server.serve_forever()
