#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
if command -v setcap >/dev/null 2>&1; then
  setcap -r /tmp/linux-security-lab/04-04-capability/python3-cap 2>/dev/null || true
fi
lab_cleanup "04-04-capability"
