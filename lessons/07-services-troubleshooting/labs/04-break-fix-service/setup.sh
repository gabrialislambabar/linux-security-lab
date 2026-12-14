#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
systemctl --user is-system-running >/dev/null 2>&1 || \
  die "no systemd user manager; run this in a desktop session"
LAB="$(lab_init "07-04-break-fix")"
mkdir -p "$HOME/.config/systemd/user"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/server.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
exec python3 -m http.server 8095 --bind 127.0.0.1
EOF
chmod 755 "$LAB/server.sh"

UNIT="$HOME/.config/systemd/user/lab-broken.service"
cat > "$UNIT" <<EOF
[Unit]
Description=Lab broken service (intentional typo)

[Service]
Type=exec
ExecStart=$LAB/servr.sh
Restart=no

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
printf 'Created %s\n' "$UNIT"
printf 'It points at servr.sh; the real file is server.sh. Diagnose, fix, verify.\n'
