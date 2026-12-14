#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "Sudoers practice runs only in the disposable container:"
  say "  ./bin/sandbox.sh lab lessons/04-sudo-least-privilege/labs/02-sudo-l-and-sudoers"
  exit 3
fi
is_root || die "run this inside the container (sandbox.sh lab does it as root)"

LAB="$(lab_init "04-02-sudoers")"
printf 'Lab directory: %s\n' "$LAB"

id alice >/dev/null 2>&1 || useradd -m -s /bin/bash alice
mkdir -p /etc/sudoers.d
chmod 750 /etc/sudoers.d

cat > "$LAB/rule-to-write.txt" <<'EOF'
# One rule, one command, one user.
# Open the policy with:  visudo -f /etc/sudoers.d/90-lab
# Add exactly this line (then save and exit):
#
# alice ALL=(root) NOPASSWD: /usr/bin/id
#
# Why NOPASSWD: here? So the lab can test the rule non-interactively.
# In real life, omit NOPASSWD unless you have a specific automation reason.
EOF

printf 'Created %s\n\n' "$LAB/rule-to-write.txt"
printf 'alice exists. /etc/sudoers.d is ready.\n'
printf 'Next: visudo -f /etc/sudoers.d/90-lab and add the rule from the file.\n'
