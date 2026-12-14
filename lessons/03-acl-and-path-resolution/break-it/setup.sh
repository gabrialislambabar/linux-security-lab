#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

# Tier 2: every case needs a second real user and root-owned fixtures.
if [[ ! -f /lab/README.md ]]; then
  say "The break-it cases need the disposable container (named users, root-owned files)."
  say "Run it from the project root:"
  say "  ./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/break-it"
  exit 3
fi
is_root || die "inside the container run this as root; ./bin/sandbox.sh lab does that for you"
need setfacl "acl"
need getfacl "acl"
need runuser "util-linux"
need useradd "shadow"

LAB="$(lab_init "03-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"
for u in alice bob; do
  id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"
done
chmod 755 "$LAB"

header "Case 01 — app.conf has an ACL wider than the task needs"
C1="$LAB/01-acl-too-wide"; mkdir -p "$C1"; chmod 755 "$C1"
printf '%s\n' '[db]' 'user = app' 'password = hunter2' > "$C1/app.conf"
chown root:root "$C1/app.conf"; chmod 0640 "$C1/app.conf"
setfacl -m u:alice:rwx "$C1/app.conf"

header "Case 02 — opt/app is not searchable by the service account"
C2="$LAB/02-parent-blocks"; mkdir -p "$C2/opt/app/bin"; chmod 755 "$C2" "$C2/opt"
printf '%s\n' '#!/bin/sh' 'echo "app started"' > "$C2/opt/app/bin/run.sh"
chown -R root:root "$C2/opt/app"; chmod 0755 "$C2/opt/app/bin/run.sh"
chmod 0760 "$C2/opt/app"

header "Case 03 — upload.txt grants rwx, but the mask says r--"
C3="$LAB/03-mask-surprise"; mkdir -p "$C3"; chmod 755 "$C3"
printf '%s\n' 'upload queue: empty' > "$C3/upload.txt"
chown root:root "$C3/upload.txt"; chmod 0640 "$C3/upload.txt"
setfacl -m u:alice:rwx,m::r-- "$C3/upload.txt"

printf '\n%-18s %-58s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-18s %-58s %s\n' "01-acl-too-wide" "$C1/app.conf" "alice can rewrite a root-owned config"
printf '%-18s %-58s %s\n' "02-parent-blocks" "$C2/opt/app/bin/run.sh" "bob gets Permission denied; root does not"
printf '%-18s %-58s %s\n' "03-mask-surprise" "$C3/upload.txt" "getfacl says rwx; alice still cannot write"
printf '\nFix the files under %s. Read each case README and answer the questions first.\n' "$LAB"
