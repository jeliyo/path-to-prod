#!/usr/bin/env bash
# One-time: create the agent's GitHub App with GitHub's manifest flow.
# You click "Create GitHub App" on GitHub, then "Install" (choose only jeliyo/path-to-prod).
# The private key goes straight to ~/.config/path-to-prod-agent/key.pem and is never printed.
set -euo pipefail
CONF="$HOME/.config/path-to-prod-agent"
mkdir -p "$CONF" && chmod 700 "$CONF"
if [[ -f "$CONF/key.pem" ]]; then
  echo "An app key already exists at $CONF/key.pem. Delete it first to create a new app." >&2
  exit 1
fi

python3 -I - "$CONF" <<'PY' &
import html, json, os, sys, threading, urllib.parse, urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer

CONF = sys.argv[1]
PORT = 8765
MANIFEST = {
    "name": "path-to-prod-agent",
    "url": "https://github.com/jeliyo/path-to-prod",
    "public": False,
    "redirect_url": f"http://127.0.0.1:{PORT}/callback",
    "hook_attributes": {"url": "https://example.com/unused", "active": False},
    "default_permissions": {"contents": "write", "pull_requests": "write", "metadata": "read"},
    "default_events": [],
}

def api(method, url):
    req = urllib.request.Request(url, method=method, headers={
        "Accept": "application/vnd.github+json", "User-Agent": "path-to-prod-setup"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)

class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, body, code=200):
        self.send_response(code)
        self.send_header("content-type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(body.encode())

    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        if u.path == "/":
            m = html.escape(json.dumps(MANIFEST), quote=True)
            return self.send(
                '<form id="f" method="post" action="https://github.com/settings/apps/new">'
                f'<input type="hidden" name="manifest" value="{m}"></form>'
                '<p>Sending you to GitHub...</p><script>document.getElementById("f").submit()</script>')
        if u.path == "/callback":
            code = urllib.parse.parse_qs(u.query).get("code", [""])[0]
            if not code:
                return self.send("Missing code", 400)
            try:
                app = api("POST", f"https://api.github.com/app-manifests/{urllib.parse.quote(code)}/conversions")
                slug, app_id = app["slug"], app["id"]
                pem_path = os.path.join(CONF, "key.pem")
                fd = os.open(pem_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
                with os.fdopen(fd, "w") as f:
                    f.write(app["pem"])
                # client_secret and webhook_secret are discarded on purpose.
                bot = api("GET", f"https://api.github.com/users/{urllib.parse.quote(slug)}%5Bbot%5D")
                with open(os.path.join(CONF, "app.env"), "w") as f:
                    f.write(f"APP_ID={app_id}\nAPP_SLUG={slug}\nBOT_USER_ID={bot['id']}\n")
                os.chmod(os.path.join(CONF, "app.env"), 0o600)
                with open(os.path.join(CONF, ".slug"), "w") as f:
                    f.write(slug)
            except Exception as e:
                self.send(f"Setup failed: {html.escape(type(e).__name__)}", 500)
                print(f"setup failed: {type(e).__name__}: {e}", file=sys.stderr)
                threading.Thread(target=srv.shutdown).start()
                return
            self.send(f"<p>Created app <b>{html.escape(slug)}</b>. Return to the terminal.</p>")
            threading.Thread(target=srv.shutdown).start()
            return
        self.send("Not found", 404)

srv = HTTPServer(("127.0.0.1", PORT), H)
srv.serve_forever()
PY
PID=$!
sleep 1
echo "Opening http://127.0.0.1:8765/ ... on GitHub, check the name and click 'Create GitHub App'."
open "http://127.0.0.1:8765/"
wait "$PID"

if [[ ! -f "$CONF/.slug" ]]; then
  echo "App was not created." >&2
  exit 1
fi
SLUG="$(cat "$CONF/.slug")"; rm -f "$CONF/.slug"
INSTALL="https://github.com/apps/$SLUG/installations/new"
echo "App created: $SLUG (key saved to $CONF/key.pem)"
echo "Next: install it on jeliyo/path-to-prod ONLY ('Only select repositories'): $INSTALL"
open "$INSTALL"
