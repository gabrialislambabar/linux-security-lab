#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "04-01-sudo-vs-root")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/policy-sheet.md" <<'EOF'
# Read my sudo policy

| Entry | Run as | Password? | Commands | Risk |
|---|---|---|---|---|
|  |  |  |  |  |

## Questions
1. Which entry gives the broadest power?
2. Is there an entry that needs no password? What could abuse it?
3. Does your account have `ALL`? If yes, is that necessary for daily work?
EOF

printf 'Created %s\n\n' "$LAB/policy-sheet.md"
printf 'Run this one read-only command:\n'
printf '  sudo -l\n'
printf 'It may ask for your password; that is expected. It runs nothing as root.\n'
printf 'Then fill the sheet and run ./cleanup.sh.\n'
