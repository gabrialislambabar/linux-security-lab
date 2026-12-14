#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "Capabilities are tested on a disposable copy of python3 inside the container:"
  say "  ./bin/sandbox.sh lab lessons/04-sudo-least-privilege/labs/04-capability-instead-of-root"
  exit 3
fi
is_root || die "run this inside the container"
need setcap "libcap"
need getcap "libcap"

LAB="$(lab_init "04-04-capability")"
printf 'Lab directory: %s\n' "$LAB"

id alice >/dev/null 2>&1 || useradd -m -s /bin/bash alice
cp "$(command -v python3)" "$LAB/python3-cap"
chown root:root "$LAB/python3-cap"
chmod 755 "$LAB/python3-cap"
chmod 755 "$LAB"

cat > "$LAB/bind80.py" <<'PY'
import socket
s = socket.socket()
s.bind(("127.0.0.1", 80))
print("bound port 80")
s.close()
PY
chmod 644 "$LAB/bind80.py"

printf 'Created %s/python3-cap (no capabilities yet).\n' "$LAB"
printf 'Run as alice, first without and then with CAP_NET_BIND_SERVICE.\n'
