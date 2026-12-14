#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "02-03-umask-defaults")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/predictions.md" <<'EOF'
# Umask predictions

| umask | File mode | Directory mode |
|---|---|---|
| 022 |  |  |
| 077 |  |  |
| 027 |  |  |
| 000 |  |  |

Why does the file start from 666 and the directory from 777?
EOF

printf 'Created %s\n\n' "$LAB/predictions.md"
printf 'Current umask:\n'
umask
printf '\nFill the table, then run the three test blocks from steps.md.\n'
printf 'Each block uses a subshell, so it cannot change your shell umask.\n'
