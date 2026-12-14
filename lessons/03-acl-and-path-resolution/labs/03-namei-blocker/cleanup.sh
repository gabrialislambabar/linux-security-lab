#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
# Restore search permission so rm can traverse the planted blocker.
chmod u+x /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web 2>/dev/null || true
lab_cleanup "03-03-namei-blocker"
