#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

# Tier 1: only /tmp, only your own files.
refuse_root
need namei "coreutils"

LAB="$(lab_init "03-03-namei-blocker")"
printf 'Lab directory: %s\n' "$LAB"

# Five path components, all owned by you, all searchable except one.
mkdir -p "$LAB/srv/opt/web/data"
printf '%s\n' 'deploy key: none, this is a fixture' > "$LAB/srv/opt/web/data/secret.txt"
chmod 755 "$LAB" "$LAB/srv" "$LAB/srv/opt" "$LAB/srv/opt/web/data"
chmod 644 "$LAB/srv/opt/web/data/secret.txt"

header "Fixture tree"
printf '%s\n' "$LAB/srv/opt/web/data/secret.txt"
stat -c '%A %a %U:%G %n' \
  "$LAB/srv" "$LAB/srv/opt" "$LAB/srv/opt/web" "$LAB/srv/opt/web/data" \
  "$LAB/srv/opt/web/data/secret.txt"

# The planted blocker: r and w stay, only the search bit is gone.
chmod 0644 "$LAB/srv/opt/web"

header "Next"
say "steps.md: the file is mode 644, yet cat fails. Find out which component blocks it."
say "  cat $LAB/srv/opt/web/data/secret.txt"
say "  namei -l $LAB/srv/opt/web/data/secret.txt"
