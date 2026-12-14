#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "08-03-disk-io")"
printf 'Lab directory: %s\n' "$LAB"

printf 'Created an empty lab directory. You will write a 200 MiB file here.\n'
printf 'Capacity is one question; saturation is another. Measure both.\n'
printf '  df -h /tmp\n'
printf '  vmstat 1 5\n'
