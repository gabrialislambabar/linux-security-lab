#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
systemctl --user stop lab-hardening 2>/dev/null || true
systemctl --user reset-failed lab-hardening 2>/dev/null || true
rm -f "$HOME/.config/systemd/user/lab-hardening.service"
systemctl --user daemon-reload 2>/dev/null || true
lab_cleanup "04-05-systemd-hardening"
