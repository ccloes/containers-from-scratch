"""The ghost ship. One page, once you get it to sail."""

import os
import signal
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PAGE = """<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>The ghost ship</title></head>
<body style="font-family: system-ui, sans-serif; max-width: 40rem; margin: 3rem auto">
<h1>👻 The ghost ship sails again</h1>
<p>Last entry in the captain's log: <em>"Changed one small thing before going home. Did not test it."</em></p>
</body>
</html>
""".encode()


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


signal.signal(signal.SIGTERM, lambda signum, frame: sys.exit(0))
print("Sailing.", flush=True)
HTTPServer((os.environ["HOST"], int(os.environ["PORT"])), Handler).serve_forever()
