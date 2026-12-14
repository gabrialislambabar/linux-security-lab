#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need unshare "util-linux is required"
LAB="$(lab_init "06-02-userns")"
printf 'Lab directory: %s\n' "$LAB"
printf 'Created an empty lab directory. The file will be created inside the namespace.\n'
