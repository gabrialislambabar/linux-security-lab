#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
lab_cleanup "06-01-capability-surface"
