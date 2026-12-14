#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

# Stop only this lab's unit. Never a system unit, never another user's unit.
systemctl --user stop lab-anatomy.service >/dev/null 2>&1 || true
systemctl --user reset-failed lab-anatomy.service >/dev/null 2>&1 || true
systemctl --user daemon-reload

lab_cleanup "07-01-unit-anatomy"
