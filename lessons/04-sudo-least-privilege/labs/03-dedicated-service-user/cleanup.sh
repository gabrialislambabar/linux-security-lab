#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
pkill -u svc-lab 2>/dev/null || true
lab_cleanup "04-03-service-user"
