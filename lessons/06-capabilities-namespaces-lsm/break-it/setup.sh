#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "These cases use file capabilities and a second user:"
  say "  ./bin/sandbox.sh lab lessons/06-capabilities-namespaces-lsm/break-it"
  exit 3
fi
is_root || die "run this inside the container"
need setcap "libcap"

LAB="$(lab_init "06-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"
id alice >/dev/null 2>&1 || useradd -m -s /bin/bash alice
chmod 755 "$LAB"

C1="$LAB/01-overprivileged-binary"; mkdir -p "$C1"
cp /usr/bin/true "$C1/admin-helper"
chown root:root "$C1/admin-helper"
chmod 755 "$C1/admin-helper"
setcap cap_sys_admin=ep "$C1/admin-helper"
printf 'A convenience helper that was given "just enough" privilege.\n' > "$C1/note.txt"

C2="$LAB/02-namespace-leak"; mkdir -p "$C2"
cat > "$C2/repro.sh" <<'EOF'
#!/bin/sh
unshare -p --fork bash -c 'echo "pid inside: $$"; ps -eo pid,comm | head'
EOF
chmod 755 "$C2/repro.sh"
printf 'The new PID namespace still shows the host process table.\n' > "$C2/note.txt"

C3="$LAB/03-wrong-capability"; mkdir -p "$C3"
cp "$(command -v python3)" "$C3/python3-helper"
chown root:root "$C3/python3-helper"
chmod 755 "$C3/python3-helper"
setcap cap_net_raw=ep "$C3/python3-helper"
cat > "$C3/bind80.py" <<'EOF'
import socket
s = socket.socket()
s.bind(("127.0.0.1", 80))
print("bound 80")
EOF
printf 'The helper was supposed to bind port 80.\n' > "$C3/note.txt"

printf '%-26s %-58s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-26s %-58s %s\n' "01-overprivileged-binary" "$C1/admin-helper" "a near-root capability on a trivial binary"
printf '%-26s %-58s %s\n' "02-namespace-leak" "$C2/repro.sh" "ps still sees host processes"
printf '%-26s %-58s %s\n' "03-wrong-capability" "$C3/python3-helper" "alice still cannot bind port 80"
printf '\nRead each README first. Fix only the capability or namespace line involved.\n'
