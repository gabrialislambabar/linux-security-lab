#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

# Tier 2: named users and real ownership, so this only runs inside the container.
if [[ ! -f /lab/README.md ]]; then
  say "This lab needs the disposable container (ACLs for a second real user)."
  say "Run it from the project root:"
  say "  ./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/labs/01-getfacl-read"
  exit 3
fi
is_root || die "inside the container run this as root; ./bin/sandbox.sh lab does that for you"
need setfacl "acl"
need getfacl "acl"
need runuser "util-linux"
need useradd "shadow"

LAB="$(lab_init "03-01-getfacl-read")"
printf 'Lab directory: %s\n' "$LAB"

for u in alice bob; do
  id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"
done

chmod 755 "$LAB"
mkdir -p "$LAB/data"
chmod 755 "$LAB/data"
printf '%s\n' 'quarterly numbers: revenue up 4%' > "$LAB/data/report.txt"
chown root:root "$LAB/data/report.txt"
chmod 0640 "$LAB/data/report.txt"
# Grant two named users, then cap everything below read with a narrow mask.
setfacl -m u:alice:rw-,u:bob:r--,m::r-- "$LAB/data/report.txt"

# An inheritance template on a directory (default ACL).
mkdir -p "$LAB/shared"
chmod 0750 "$LAB/shared"
setfacl -d -m u:alice:rwx "$LAB/shared"

header "data/report.txt"
getfacl -p "$LAB/data/report.txt"

header "shared/ (default ACL template)"
getfacl -p "$LAB/shared"

header "Next"
say "Follow steps.md. Both users exist; test them with runuser:"
say "  runuser -u alice -- cat $LAB/data/report.txt"
say "  runuser -u bob   -- cat $LAB/data/report.txt"
