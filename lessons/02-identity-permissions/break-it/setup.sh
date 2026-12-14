#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "02-break-it")"
printf 'Lab directory: %s\n' "$LAB"

C1="$LAB/01-world-writable-config"; mkdir -p "$C1"
printf '%s\n' '[db]' 'user = app' 'password = hunter2' > "$C1/app.conf"
chmod 666 "$C1/app.conf"

C2="$LAB/02-setuid-own-binary"; mkdir -p "$C2"
cp /usr/bin/true "$C2/deploy-helper"
chmod 4755 "$C2/deploy-helper"
printf 'deploy-helper is meant to run maintenance; it has no reason to be setuid.\n' > "$C2/README-note.txt"

C3="$LAB/03-shared-dir-no-sticky"; mkdir -p "$C3/shared"
chmod 777 "$C3/shared"
printf 'team notes\n' > "$C3/shared/alice-note.txt"

C4="$LAB/04-home-dir-too-open"; mkdir -p "$C4/home/.ssh"
printf 'FAKE KEY - lab only\n' > "$C4/home/.ssh/id_ed25519"
chmod 600 "$C4/home/.ssh/id_ed25519"
chmod 700 "$C4/home/.ssh"
chmod 777 "$C4/home"

printf '\n%-28s %-56s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-28s %-56s %s\n' "01-world-writable-config" "$C1/app.conf" "any user can rewrite the DB password"
printf '%-28s %-56s %s\n' "02-setuid-own-binary" "$C2/deploy-helper" "an unnecessary s bit on an executable"
printf '%-28s %-56s %s\n' "03-shared-dir-no-sticky" "$C3/shared" "anyone can delete alice-note.txt"
printf '%-28s %-56s %s\n' "04-home-dir-too-open" "$C4/home" "the private directory is world-writable"
printf '\nRead each case README first. Fix files under %s, then run ./cleanup.sh.\n' "$LAB"
