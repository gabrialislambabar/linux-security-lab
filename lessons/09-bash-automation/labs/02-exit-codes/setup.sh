#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need mktemp "coreutils"
LAB="$(lab_init "09-02-exit-codes")"
printf 'Lab directory: %s\n' "$LAB"

mkdir -p -- "$LAB/src"
printf 'payload for the copy test\n' > "$LAB/src/input.txt"

cat > "$LAB/copy-pair.sh" <<'SCRIPT'
#!/usr/bin/env bash
# copy-pair.sh — copy SRC to DST and always remove the temporary file.
set -euo pipefail

usage() { printf 'usage: %s SRC DST\n' "$0" >&2; exit 2; }

if [[ $# -ne 2 ]]; then
  usage
fi

src="$1"
dst="$2"
tmp="$(mktemp --suffix=.tmp "${dst}.XXXXXX")"
trap 'rm -f -- "$tmp"; printf "trap: removed temp file\n" >&2' EXIT

if [[ ! -f "$src" ]]; then
  printf 'ERROR: no such file: %s\n' "$src" >&2
  exit 1
fi

cp -- "$src" "$tmp"
mv -- "$tmp" "$dst"
trap - EXIT
printf 'copied %s to %s\n' "$src" "$dst"
SCRIPT

cat > "$LAB/assert-exit-codes.sh" <<'SCRIPT'
#!/usr/bin/env bash
# assert-exit-codes.sh — runs copy-pair.sh three ways and prints each exit code.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

run() {
  local label="$1"
  shift
  local code=0
  "$@" >/dev/null 2>&1 || code=$?
  printf '%s exit=%s\n' "$label" "$code"
}

run missing-arg "${here}/copy-pair.sh"
run missing-source "${here}/copy-pair.sh" "${here}/src/nope.txt" "${here}/src/out.txt"
run success "${here}/copy-pair.sh" "${here}/src/input.txt" "${here}/src/out.txt"
SCRIPT

chmod 755 -- "$LAB/copy-pair.sh" "$LAB/assert-exit-codes.sh"
chmod 644 -- "$LAB/src/input.txt"

header "created"
printf '  %s\n' "$LAB/copy-pair.sh" "$LAB/assert-exit-codes.sh" "$LAB/src/input.txt"
header "run this next"
printf '  cd %s\n' "$LAB"
printf '  ./assert-exit-codes.sh\n'
printf '  ./copy-pair.sh\n'
printf '  ./copy-pair.sh src/nope.txt src/out.txt\n'
printf '  ./copy-pair.sh src/input.txt src/out.txt\n'
printf 'expected exit codes are 2, 1, and 0 in that order.\n'
