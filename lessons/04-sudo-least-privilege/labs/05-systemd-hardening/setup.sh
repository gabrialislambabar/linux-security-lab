#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
systemctl --user is-system-running >/dev/null 2>&1 || \
  die "no systemd user manager; this lab needs a logged-in user session (Tier 3)"
LAB="$(lab_init "04-05-systemd-hardening")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/observe.md" <<'EOF'
# Hardening observation

| Property | Requested | Actual | Applied? |
|---|---|---|---|
| NoNewPrivileges | yes |  |  |
| PrivateTmp | yes |  |  |
| User | (none) |  |  |

## Questions
1. Which property is enforced by the kernel and which by a mount namespace?
2. Did the user manager accept every property? If not, which one was refused and why?
3. What privilege did the unit lose compared with a normal user process?
EOF

printf 'Created %s\n\n' "$LAB/observe.md"
printf 'Start a transient user unit from steps.md, then fill the table.\n'
printf 'This lab never touches system units and never uses sudo.\n'
