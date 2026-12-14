#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "This lab creates a service user and runs a process:"
  say "  ./bin/sandbox.sh lab lessons/04-sudo-least-privilege/labs/03-dedicated-service-user"
  exit 3
fi
is_root || die "run this inside the container"

LAB="$(lab_init "04-03-service-user")"
printf 'Lab directory: %s\n' "$LAB"

id svc-lab >/dev/null 2>&1 || \
  useradd --system --no-create-home --shell /usr/sbin/nologin svc-lab
chmod 755 "$LAB"

cat > "$LAB/server.py" <<'PY'
import http.server

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"hello from a non-root service\n")
    def log_message(self, *args):
        pass

http.server.HTTPServer(("127.0.0.1", 8081), Handler).serve_forever()
PY

cat > "$LAB/service-data.txt" <<'EOF'
This file is owned by svc-lab. The service can read it; nobody else needs write.
EOF
chown -R svc-lab:svc-lab "$LAB/server.py" "$LAB/service-data.txt"
chmod 640 "$LAB/service-data.txt"
chmod 755 "$LAB"

printf 'Created %s and user svc-lab (no login shell).\n' "$LAB/server.py"
printf '\nStart it as the service user (one command, background):\n'
printf '  runuser -u svc-lab -- python3 %s/server.py &\n' "$LAB"
printf 'Then inspect with ps and ss from steps.md.\n'
