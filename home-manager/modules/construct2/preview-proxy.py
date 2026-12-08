"""Serializing proxy for Construct 2's preview server running under Wine.

Construct 2's built-in HTTP server (127.0.0.1:50000) drops some requests
when it gets three or more at once under Wine: those connections never get a
reply, so a browser loading the preview (~6 parallel requests) stays blank.
One request at a time always works. This proxy accepts the browser's
parallel requests and forwards them to Construct 2 strictly one by one,
retrying any request that still gets no answer.
"""
import http.client
import http.server
import os
import threading

UPSTREAM_HOST = "127.0.0.1"
UPSTREAM_PORT = int(os.environ.get("C2_UPSTREAM_PORT", "50000"))
LISTEN_PORT = int(os.environ.get("C2_PROXY_PORT", "50080"))
TIMEOUT = float(os.environ.get("C2_TIMEOUT", "4"))
ATTEMPTS = 3
HOP = {"connection", "keep-alive", "proxy-connection", "transfer-encoding",
       "te", "trailer", "upgrade", "host", "content-length"}

lock = threading.Lock()


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *args):
        pass

    def handle(self):
        try:
            super().handle()
        except (BrokenPipeError, ConnectionResetError):
            pass  # browser closed the tab or gave up; nothing to do

    def forward(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        headers = {k: v for k, v in self.headers.items() if k.lower() not in HOP}
        headers["Host"] = f"localhost:{UPSTREAM_PORT}"
        headers["Connection"] = "close"
        result = None
        with lock:
            for _ in range(ATTEMPTS):
                conn = http.client.HTTPConnection(UPSTREAM_HOST, UPSTREAM_PORT, timeout=TIMEOUT)
                try:
                    conn.request(self.command, self.path, body=body, headers=headers)
                    resp = conn.getresponse()
                    data = resp.read() if self.command != "HEAD" else b""
                    result = (resp.status, resp.reason, resp.getheaders(), data)
                    break
                except (OSError, http.client.HTTPException):
                    continue
                finally:
                    conn.close()
        if result is None:
            msg = b"Construct 2 preview server did not respond (is a preview running?)\n"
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
