#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "05-02-detect-tamper")"
printf 'Lab directory: %s\n' "$LAB"

printf 'The quick brown fox jumps over the lazy dog.\n' > "$LAB/message.txt"
cp -p "$LAB/message.txt" "$LAB/reference.txt"
printf 'Created message.txt and an identical reference.txt.\n'
printf 'You will change one byte without changing size or mtime.\n'
