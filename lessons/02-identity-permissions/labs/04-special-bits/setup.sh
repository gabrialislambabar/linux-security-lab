#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "02-04-special-bits")"
printf 'Lab directory: %s\n' "$LAB"

cp /usr/bin/true "$LAB/setuid-demo"
cp /usr/bin/true "$LAB/setgid-demo"
cp /usr/bin/true "$LAB/plain-demo"
chmod 4755 "$LAB/setuid-demo"
chmod 2755 "$LAB/setgid-demo"
chmod 0755 "$LAB/plain-demo"

mkdir "$LAB/shared-drop"
chmod 1777 "$LAB/shared-drop"
mkdir "$LAB/team-dir"
chmod 2775 "$LAB/team-dir"
touch "$LAB/team-dir/before.txt"
chmod 664 "$LAB/team-dir/before.txt"

cat > "$LAB/classify.md" <<'EOF'
# Classify the special bits

| Path | Special bit (setuid/setgid/sticky/none) | Mode | What it changes |
|---|---|---|---|
| setuid-demo |  |  |  |
| setgid-demo |  |  |  |
| shared-drop |  |  |  |
| team-dir |  |  |  |
| team-dir/before.txt |  |  |  |

These fixtures are owned by **you**, so setuid here does not grant root. The point
is to recognise and remove the bit, not to exploit it.
EOF

printf 'Created %s\n\n' "$LAB/classify.md"
printf 'Run one at a time:\n'
printf '  stat -c "%%A %%a %%U:%%G %%n" /tmp/linux-security-lab/02-04-special-bits/*\n'
printf '  find /tmp/linux-security-lab/02-04-special-bits -perm /6000 -printf "%%M %%p\\n"\n'
printf '  touch /tmp/linux-security-lab/02-04-special-bits/team-dir/after.txt\n'
printf '  stat -c "%%A %%a %%G %%n" /tmp/linux-security-lab/02-04-special-bits/team-dir/after.txt\n'
