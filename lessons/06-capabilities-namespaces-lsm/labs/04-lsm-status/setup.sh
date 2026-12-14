#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "06-04-lsm-status")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/lsm-sheet.md" <<'EOF'
# LSM status

| Item | Command | Observed |
|---|---|---|
| Active LSMs | `cat /sys/kernel/security/lsm` | |
| My current LSM label | `cat /proc/self/attr/current` | |
| Lockdown mode | `cat /sys/kernel/security/lockdown` | |
| securityfs entries | `ls /sys/kernel/security` | |
| AppArmor status | `aa-status` (if present) | |
| SELinux status | `sestatus` (if present) | |

## Questions
1. Which module is always present in the LSM list?
2. Does your shell have a non-empty LSM label? What does the answer mean?
3. What is the difference between DAC and MAC?
4. What would change if AppArmor were enforcing a profile on this process? (Do not
   enable it.)
EOF

printf 'Created %s\n\n' "$LAB/lsm-sheet.md"
printf 'Run the read-only commands in the sheet. Do not write to /sys/kernel/security.\n'
