#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need unshare "util-linux is required"
need lsns "util-linux is required"
LAB="$(lab_init "06-03-namespace-map")"
printf 'Lab directory: %s\n' "$LAB"
printf 'Read namespace inodes before and after entering a new network namespace.\n'
