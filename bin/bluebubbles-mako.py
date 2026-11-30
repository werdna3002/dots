#!/usr/bin/env python3

import json
import os
import subprocess
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from urllib.parse import urlparse, parse_qs

CONFIG = Path.home() / ".config/bluebubbles-mako"
TOKEN = (CONFIG / "token").read_text().strip()
PORT = 8765

# Set this to the IPv4 address from `tailscale ip -4`.
HOST = "127.0.0.1"


class WebhookHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        request = urlparse(self.path)

        if request.path != "/bluebubbles":
            self.send_error(404)
            return

        supplied = parse_qs(request.query).get("token", [""])[0]
        if supplied != TOKEN:
            self.send_error(403)
            return

        try:
            length = int(self.headers.get("Content-Length", "0"))
            if not 0 < length <= 1_000_000:
                self.send_error(400)
                return

            payload = json.loads(self.rfile.read(length))
            event = payload.get("type", "")
            data = payload.get("data") or {}

            # Only notify for new incoming messages.
            if event != "new-message":
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b"ignored")
                return

            if data.get("isFromMe", False):
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b"ignored")
                return

            handle = data.get("handle") or {}
            chat = data.get("chat") or {}
            sender = (
                handle.get("displayName")
                or handle.get("address")
                or chat.get("displayName")
                or "New message"
            )

            message = data.get("text") or ""
            if not isinstance(message, str):
                message = ""
            if not message:
                message = "New message received"

            # Keep notifications short and safe to display.
            sender = str(sender)[:120]
            message = message[:500]

            subprocess.run(
                [
                    "notify-send",
                    "--app-name=BlueBubbles",
                    "--icon=mail-message-new",
                    "--",
                    sender,
                    message,
                ],
                check=False,
                timeout=5,
            )

            self.send_response(200)
            self.end_headers()
            self.wfile.write(b"ok")

        except (ValueError, TypeError, json.JSONDecodeError):
            self.send_error(400, "Invalid webhook JSON")
        except Exception as exc:
            print(f"Webhook error: {exc}", flush=True)
            self.send_error(500)

    def log_message(self, fmt, *args):
        print(fmt % args, flush=True)


server = HTTPServer((HOST, PORT), WebhookHandler)
print(f"Listening on {HOST}:{PORT}", flush=True)
server.serve_forever()
