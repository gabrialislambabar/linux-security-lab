#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need date "coreutils"
LAB="$(lab_init "09-01-variables-loops")"
printf 'Lab directory: %s\n' "$LAB"

mkdir -p -- "$LAB/data"
printf 'alpha\n' > "$LAB/data/alpha.txt"
printf 'beta\n' > "$LAB/data/beta.txt"
printf 'a file name with spaces on purpose\n' > "$LAB/data/notes with space.txt"

cat > "$LAB/greet.sh" <<'SCRIPT'
#!/usr/bin/env bash
# greet.sh — the starter script for Lab 09-01.
set -euo pipefail

name="${1:-}"
repeat="${2:-1}"

if [[ -z "$name" ]]; then
  printf 'usage: %s NAME [COUNT]\n' "$0" >&2
  exit 2
fi

today="$(date +%F)"
printf 'Hello, %s. Today is %s.\n' "$name" "$today"

i=1
while [[ "$i" -le "$repeat" ]]; do
  printf '  line %s of %s\n' "$i" "$repeat"
  i=$((i + 1))
done
SCRIPT

cat > "$LAB/list-data.sh" <<'SCRIPT'
#!/usr/bin/env bash
# list-data.sh — print every file in data/ with a running count.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
data_dir="${here}/data"
count=0

for f in "$data_dir"/*; do
  [[ -e "$f" ]] || continue
  count=$((count + 1))
  printf 'file %s: %s\n' "$count" "$(basename -- "$f")"
done

printf 'total=%s\n' "$count"
SCRIPT

chmod 755 -- "$LAB/greet.sh" "$LAB/list-data.sh"
chmod 644 -- "$LAB"/data/*

header "created"
printf '  %s\n' "$LAB/greet.sh" "$LAB/list-data.sh" "$LAB/data/alpha.txt" \
  "$LAB/data/beta.txt" "$LAB/data/notes with space.txt"
header "run this next"
printf '  cd %s\n' "$LAB"
printf '  ./greet.sh Ada\n'
printf '  ./greet.sh Ada 3\n'
printf '  ./greet.sh\n'
printf '  ./list-data.sh\n'
printf 'shellcheck is optional: no lab script needs it.\n'
