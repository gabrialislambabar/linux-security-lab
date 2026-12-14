#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "05-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"

# Case 01: content swapped, size and mtime preserved.
C1="$LAB/01-silent-file-swap"; mkdir -p "$C1"
printf 'db_password=original-value\n' > "$C1/app.conf.orig"
cp -p "$C1/app.conf.orig" "$C1/app.conf"
printf 'Xb_password=original-value\n' > "$C1/app.conf"
touch -r "$C1/app.conf.orig" "$C1/app.conf"
(cd "$C1" && sha256sum app.conf.orig > baseline.sha256)
printf 'The monitoring dashboard says size and mtime never changed.\n' > "$C1/note.txt"

# Case 02: the manifest agrees with the tampered file.
C2="$LAB/02-tampered-manifest"; mkdir -p "$C2"
printf 'release=1.0\n' > "$C2/data.bin"
(cd "$C2" && sha256sum data.bin > manifest.sha256)
printf 'release=9.9\n' > "$C2/data.bin"
(cd "$C2" && sha256sum data.bin > manifest.sha256)
printf 'A second copy from the build server says something different.\n' > "$C2/README-note.txt"
(cd "$C2" && printf '%s  data.bin\n' "$(printf 'release=1.0\n' | sha256sum | cut -d' ' -f1)" > manifest.sha256.buildserver)

# Case 03: config changed, process still holds the old value.
C3="$LAB/03-config-changed-not-restarted"; mkdir -p "$C3"
printf 'listen_port=8080\n' > "$C3/config.txt"
printf 'started with listen_port=8080\n' > "$C3/loaded.log"
printf '4242\n' > "$C3/server.pid"
printf 'config.txt now says 9090; the service is still serving 8080.\n' > "$C3/note.txt"

printf '%-30s %-56s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-30s %-56s %s\n' "01-silent-file-swap" "$C1/app.conf" "hash mismatch, metadata identical"
printf '%-30s %-56s %s\n' "02-tampered-manifest" "$C2/data.bin" "the local manifest agrees with the change"
printf '%-30s %-56s %s\n' "03-config-changed-not-restarted" "$C3/config.txt" "file and process disagree"
printf '\nRead each README; fix the evidence, not the symptom.\n'
