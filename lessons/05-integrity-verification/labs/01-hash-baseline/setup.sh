#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "05-01-hash-baseline")"
printf 'Lab directory: %s\n' "$LAB"

printf 'alpha\n' > "$LAB/app.conf"
printf 'beta\n'  > "$LAB/notes.txt"
printf 'gamma\n' > "$LAB/data.bin"

printf 'Created three files. Record a baseline, verify it, then remove one file.\n'
printf 'Everything happens under %s.\n' "$LAB"
