#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"
for u in lab-bad-exec lab-port-a lab-port-b lab-user lab-needs-missing; do
  systemctl --user stop "$u" 2>/dev/null || true
  systemctl --user reset-failed "$u" 2>/dev/null || true
  rm -f "$HOME/.config/systemd/user/$u.service"
done
systemctl --user daemon-reload 2>/dev/null || true
lab_cleanup "07-break-it"
