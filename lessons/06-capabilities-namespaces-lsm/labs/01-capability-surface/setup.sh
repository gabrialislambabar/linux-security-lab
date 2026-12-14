#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need capsh "libcap is required for this lab"
LAB="$(lab_init "06-01-capability-surface")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/capability-sheet.md" <<'EOF'
# Capability surface

| Item | Your value |
|---|---|
| CapEff (hex) | |
| Decoded CapEff names | |
| CapBnd (hex) | |
| Number of capabilities in the bounding set | |
| Three file capabilities found on this system | |

## Questions
1. Why is CapEff zero for a normal user shell?
2. What does the bounding set prevent even if a binary has a file capability?
3. Which capability would a program need to bind port 80?
EOF

printf 'Created %s\n\n' "$LAB/capability-sheet.md"
printf 'Run these read-only commands one at a time:\n'
printf '  capsh --print\n'
printf "  grep '^Cap' /proc/self/status\n"
printf '  capsh --decode=0000000000000000\n'
printf '  getcap -r /usr/bin 2>/dev/null | head\n'
