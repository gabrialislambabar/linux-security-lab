#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
pkill -f '/tmp/linux-security-lab/08-02-memory/allocate.py' 2>/dev/null || true
lab_cleanup "08-02-memory"
