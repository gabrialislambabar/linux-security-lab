#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

# Tier 2: alice and bob must be real users with real uids.
if [[ ! -f /lab/README.md ]]; then
  say "This lab needs the disposable container (ACLs for a second real user)."
  say "Run it from the project root:"
  say "  ./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/labs/02-setfacl-minimum"
  exit 3
fi
is_root || die "inside the container run this as root; ./bin/sandbox.sh lab does that for you"
need setfacl "acl"
need getfacl "acl"
need runuser "util-linux"
need useradd "shadow"

LAB="$(lab_init "03-02-setfacl-minimum")"
printf 'Lab directory: %s\n' "$LAB"

for u in alice bob; do
  id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"
done

chmod 755 "$LAB"
mkdir -p "$LAB/share"
chmod 755 "$LAB/share"
printf '%s\n' 'root-only note: rotate the db password on friday' > "$LAB/share/notes.txt"
chown root:root "$LAB/share/notes.txt"
chmod 0600 "$LAB/share/notes.txt"

header "Baseline — no ACL yet"
getfacl -p "$LAB/share/notes.txt"
ls -l "$LAB/share/notes.txt"

header "Next"
say "Now do steps.md: grant alice r-- and nothing else, then verify bob is still out."
say "  setfacl -m u:alice:r-- $LAB/share/notes.txt"
say "  runuser -u alice -- cat $LAB/share/notes.txt"
say "  runuser -u bob   -- cat $LAB/share/notes.txt"
