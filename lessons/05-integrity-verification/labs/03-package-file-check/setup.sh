#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need pacman "this lab reads the package database; pacman is required"
LAB="$(lab_init "05-03-package-check")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/sheet.md" <<'EOF'
# Package file check

Package checked: ______

| Field | Value |
|---|---|
| total files | |
| altered files | |
| backup-file lines | |
| exit status | |

## Questions
1. What does "altered files" count, and what does it exclude?
2. Why can a backup file show a checksum mismatch while the package is healthy?
3. What can this check NOT detect?
EOF

printf 'Created %s\n\n' "$LAB/sheet.md"
printf 'Run: pacman -Qkk bash\n'
printf 'Read the last line and the backup-file lines carefully.\n'
