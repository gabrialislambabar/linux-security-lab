#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

refuse_root
systemctl --user is-system-running >/dev/null 2>&1 || \
  die "no systemd user manager; run this in a desktop session"
LAB="$(lab_init "07-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"
UNIT_DIR="$HOME/.config/systemd/user"
mkdir -p "$UNIT_DIR"
chmod 755 "$LAB"

make_unit() {
  local name="$1" body="$2"
  printf '%s\n' "$body" > "$UNIT_DIR/$name"
}

make_unit lab-bad-exec.service '[Unit]
Description=Lab case: bad ExecStart

[Service]
Type=simple
ExecStart=/usr/bin/definitely-not-installed
Restart=no'
printf 'The service points at a program that does not exist.\n' > "$LAB/01-note.txt"

make_unit lab-port-a.service '[Unit]
Description=Lab case: port A

[Service]
Type=simple
ExecStart=/usr/bin/python3 -m http.server 8090 --bind 127.0.0.1
Restart=no'
make_unit lab-port-b.service '[Unit]
Description=Lab case: port B

[Service]
Type=simple
ExecStart=/usr/bin/python3 -m http.server 8090 --bind 127.0.0.1
Restart=no'
printf 'Both units want 127.0.0.1:8090.\n' > "$LAB/02-note.txt"

make_unit lab-user.service '[Unit]
Description=Lab case: wrong User= in a user unit

[Service]
Type=simple
User=root
ExecStart=/usr/bin/sleep 120
Restart=no'
printf 'This is a user unit, not a system unit.\n' > "$LAB/03-note.txt"

make_unit lab-needs-missing.service '[Unit]
Description=Lab case: missing dependency
Requires=lab-missing.service
After=lab-missing.service

[Service]
Type=simple
ExecStart=/usr/bin/sleep 120
Restart=no'
printf 'The required unit was never created.\n' > "$LAB/04-note.txt"

systemctl --user daemon-reload
printf '%-30s %-58s %s\n' "CASE" "UNIT" "SYMPTOM"
printf '%-30s %-58s %s\n' "01-bad-execstart" "lab-bad-exec.service" "fails with 203/EXEC"
printf '%-30s %-58s %s\n' "02-port-conflict" "lab-port-a + lab-port-b" "second start cannot bind"
printf '%-30s %-58s %s\n' "03-wrong-unit-user" "lab-user.service" "user manager refuses User=root"
printf '%-30s %-58s %s\n' "04-missing-dependency" "lab-needs-missing.service" "start fails on Requires="
printf '\nRead each README first. Do not touch units without the lab- prefix.\n'
