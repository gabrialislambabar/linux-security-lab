#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"
rm -f /etc/sudoers.d/90-alice /etc/sudoers.d/90-find 2>/dev/null || true
lab_cleanup "04-break-it"
