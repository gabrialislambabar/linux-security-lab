#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "02-01-who-am-i")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/answers.md" <<'EOF'
# Who am I?

| Question | Your answer |
|---|---|
| Real UID (number and name) | |
| Effective UID (number and name) | |
| Primary GID (number and name) | |
| Supplementary group names | |
| Which group gives you admin rights on Arch? | |
| UID 0 inside `unshare -Ur` | |
| Your UID outside that namespace | |

## Explain
1. Why can real and effective UID differ? Give one program that makes them differ.
2. What is a supplementary group used for?
3. Why is "root" a name for UID 0, not the other way around?
EOF

printf 'Created %s\n\n' "$LAB/answers.md"
printf 'Run these one at a time and fill the sheet:\n'
printf '  id\n'
printf '  id -u\n'
printf '  id -g\n'
printf '  id -G\n'
printf '  groups\n'
printf '  getent group wheel\n'
printf '\nOptional namespace check (safe, unprivileged):\n'
printf "  unshare -Ur bash -c 'id; echo outside=\$(id -u)'\n"
printf '\nThen: ./cleanup.sh\n'
