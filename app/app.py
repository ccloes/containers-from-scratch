"""The ship's status board: a tiny web app.

    python3 app.py            then open http://localhost:8000

Settings come from the environment, so the same code runs on a laptop and in a container:

    HOST          address to listen on       (default 127.0.0.1: this machine only)
    PORT          port to listen on          (default 8000)
    DATA_DIR      folder for the log's file  (default ./data)
    DATABASE_URL  keep the log in PostgreSQL instead of a file
"""

import json
import os
import signal
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs

import board
import logbook

MAX_FORM_BYTES = 10_000


class Handler(BaseHTTPRequestHandler):
    log = None  # the Logbook, set in main()

    def do_GET(self):
        try:
            if self.path == "/":
                page = board.render_page(board.load_crew(), self.log.entries())
                self.reply(200, "text/html", page)
            elif self.path == "/health":
                self.reply(200, "application/json", json.dumps({"status": "ok", **self.log.summary()}))
            else:
                self.reply(404, "text/plain", "Not found\n")
        except logbook.Unavailable as problem:
            self.log_unavailable(problem)

    def do_POST(self):
        if self.path != "/log":
            self.reply(404, "text/plain", "Not found\n")
            return
        length = int(self.headers.get("Content-Length") or 0)
        if length > MAX_FORM_BYTES:
            self.reply(413, "text/plain", "That entry is too long\n")
            return
        form = parse_qs(self.rfile.read(length).decode("utf-8", "replace"))
        author = form.get("author", [""])[0].strip()
        message = form.get("message", [""])[0].strip()
        if not author or not message:
            self.reply(400, "text/plain", "An entry needs an author and a message\n")
            return
        try:
            self.log.add(author, message)
        except logbook.Unavailable as problem:
            self.log_unavailable(problem)
            return
        self.send_response(303)  # back to the board
        self.send_header("Location", "/")
        self.send_header("Content-Length", "0")
        self.end_headers()

    def log_unavailable(self, problem):
        print(f"Cannot reach the log: {problem}", file=sys.stderr, flush=True)
        self.reply(503, "application/json", json.dumps({"status": "the log is unavailable"}))

    def reply(self, code, kind, body):
        data = body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", f"{kind}; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


def stop(signum, frame):
    # `docker stop` sends SIGTERM. Without this, Docker waits 10 seconds and then kills us.
    print("Asked to stop. Board switched off.", flush=True)
    sys.exit(0)


def main():
    signal.signal(signal.SIGTERM, stop)
    host = os.environ.get("HOST", "127.0.0.1")
    port = int(os.environ.get("PORT", "8000"))
    try:
        Handler.log = logbook.open_logbook()
    except logbook.Unavailable as problem:
        sys.exit(f"Cannot open the log: {problem}")
    server = ThreadingHTTPServer((host, port), Handler)
    print(f"Status board on http://{host}:{port}, log kept in {Handler.log.kind}  (Ctrl+C to stop)", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nBoard switched off.")


if __name__ == "__main__":
    main()
