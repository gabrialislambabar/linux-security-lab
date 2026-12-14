#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

# Only this lab's unit. Journal entries are left in place on purpose: they are the
# lesson, and the journal rotates on its own.
systemctl --user stop lab-fail.service >/dev/null 2>&1 || true
systemctl --user reset-failed lab-fail.service >/dev/null 2>&1 || true
systemctl --user daemon-reload

lab_cleanup "07-02-logs-as-evidence"
