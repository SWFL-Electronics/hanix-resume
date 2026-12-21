"""Serve the original resume site and a readiness endpoint."""

from __future__ import annotations

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class ResumeHandler(SimpleHTTPRequestHandler):
    """Serve static files from the packaged resume site."""

    def do_GET(self) -> None:
        """Return readiness or delegate a static request."""
        if self.path == "/health":
            self.send_response(200)
            self.send_header("Content-Type", "text/plain; charset=utf-8")
            self.end_headers()
            self.wfile.write(b"ready\n")
            return
        super().do_GET()


def main() -> None:
    """Start the static site server."""
    parser = argparse.ArgumentParser()
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8092)
    parser.add_argument("--site", type=Path, default=Path(__file__).parent / "site")
    arguments = parser.parse_args()
    handler = partial(ResumeHandler, directory=str(arguments.site))
    with ThreadingHTTPServer((arguments.host, arguments.port), handler) as server:
        server.serve_forever()


if __name__ == "__main__":
    main()
