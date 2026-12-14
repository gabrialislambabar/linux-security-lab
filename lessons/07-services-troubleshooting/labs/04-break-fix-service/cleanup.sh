#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
systemctl --user stop lab-broken 2>/dev/null || true
systemctl --user reset-failed lab-broken 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/lab-broken.service"
systemctl --user daemon-reload 2>/dev/null || true
lab_cleanup "07-04-break-fix"
