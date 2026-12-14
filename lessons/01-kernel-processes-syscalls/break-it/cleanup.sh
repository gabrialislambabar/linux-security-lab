#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

# Stop the fixtures the learner started, but only those under this lab path.
pkill -f '/tmp/linux-security-lab/01-break-it' 2>/dev/null || true
lab_cleanup "01-break-it"
