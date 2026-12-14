#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "These cases need a real user and root-owned files:"
  say "  ./bin/sandbox.sh lab lessons/04-sudo-least-privilege/break-it"
  exit 3
fi
is_root || die "run this inside the container"
need useradd "shadow"

LAB="$(lab_init "04-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"
id alice >/dev/null 2>&1 || useradd -m -s /bin/bash alice
chmod 755 "$LAB"

C1="$LAB/01-nopasswd-all"; mkdir -p "$C1"
cat > "$C1/90-alice.sudoers" <<'EOF'
# Installed in a real incident, not in this lab.
alice ALL=(ALL) NOPASSWD: ALL
EOF
printf 'alice: full root, no password, every command.\n' > "$C1/note.txt"

C2="$LAB/02-wildcard-injection"; mkdir -p "$C2"
cat > "$C2/90-find.sudoers" <<'EOF'
alice ALL=(root) NOPASSWD: /usr/bin/find *
EOF
cat > "$C2/cleanup.sh" <<'EOF'
#!/bin/sh
# What the operator thinks this does: clean old logs as root.
exec sudo -n /usr/bin/find /var/tmp/lab-logs -name '*.log' -delete
EOF
chmod 755 "$C2/cleanup.sh"
printf 'The policy intends to allow one read-only find command.\n' > "$C2/note.txt"

C3="$LAB/03-service-as-root"; mkdir -p "$C3"
cat > "$C3/lab-rootsvc.service" <<'EOF'
[Unit]
Description=Lab demo service (runs as root)

[Service]
ExecStart=/usr/bin/python3 -m http.server 8082
User=root
Restart=no

[Install]
WantedBy=default.target
EOF
cat > "$C3/server-note.txt" <<'EOF'
The service only serves a static directory on port 8082.
It has no reason to run as root.
EOF

C4="$LAB/04-setuid-vs-capability"; mkdir -p "$C4"
cp "$(command -v python3)" "$C4/python3-suid"
chown root:root "$C4/python3-suid"
chmod 4755 "$C4/python3-suid"
cat > "$C4/bind80.py" <<'EOF'
import socket
s = socket.socket()
s.bind(("127.0.0.1", 80))
print("bound 80")
EOF
printf 'The helper only needs to bind port 80.\n' > "$C4/note.txt"

printf '%-26s %-58s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-26s %-58s %s\n' "01-nopasswd-all" "$C1/90-alice.sudoers" "any alice process is root"
printf '%-26s %-58s %s\n' "02-wildcard-injection" "$C2/90-find.sudoers" "a wildcard turns find into a shell"
printf '%-26s %-58s %s\n' "03-service-as-root" "$C3/lab-rootsvc.service" "unnecessary User=root"
printf '%-26s %-58s %s\n' "04-setuid-vs-capability" "$C4/python3-suid" "setuid root for one bind"
printf '\nRead each README first. Do not install the policy files; reason about them.\n'
