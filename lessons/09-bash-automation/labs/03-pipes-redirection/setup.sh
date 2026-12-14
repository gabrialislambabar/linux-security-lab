#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need grep "coreutils"
LAB="$(lab_init "09-03-pipes-redirection")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/events.log" <<'LOG'
2024-05-01T08:00:01 user=alice action=login status=ok
2024-05-01T08:01:12 user=bob action=login status=ok
2024-05-01T08:02:40 user=alice action=read status=denied
2024-05-01T08:03:05 user=carol action=login status=ok
2024-05-01T08:04:19 user=alice action=write status=ok
2024-05-01T08:05:33 user=bob action=read status=denied
2024-05-01T08:06:47 user=bob action=write status=ok
2024-05-01T08:07:58 user=alice action=read status=denied
2024-05-01T08:08:22 user=carol action=read status=denied
2024-05-01T08:09:10 user=carol action=write status=ok
2024-05-01T08:10:31 user=bob action=logout status=ok
2024-05-01T08:11:44 user=alice action=logout status=ok
LOG

cat > "$LAB/verify-report.sh" <<'SCRIPT'
#!/usr/bin/env bash
# verify-report.sh — checks the shape of report.txt against the lab format.
set -uo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
report="${1:-${here}/report.txt}"
fail=0

if [[ ! -f "$report" ]]; then
  printf 'FAIL: %s not found\n' "$report"
  exit 1
fi

require() {
  if grep -Eq -- "$1" "$report"; then
    printf 'ok: %s\n' "$2"
  else
    printf 'FAIL: %s\n' "$2"
    fail=1
  fi
}

require '^Report generated [0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$' 'timestamp line'
require '^total=12$' 'total=12'
require '^denied=4$' 'denied=4'
require '^ok=8$' 'ok=8'
require '^denied-by-user:$' 'denied-by-user heading'
require '^2 alice$' '2 alice'
require '^1 bob$' '1 bob'
require '^1 carol$' '1 carol'

lines="$(wc -l < "$report")"
if [[ "$lines" -eq 8 ]]; then
  printf 'ok: 8 lines\n'
else
  printf 'FAIL: %s lines, expected 8\n' "$lines"
  fail=1
fi

if [[ "$fail" -eq 0 ]]; then
  printf 'PASS: format\n'
  exit 0
fi
printf 'FAIL: format\n'
exit 1
SCRIPT

chmod 755 -- "$LAB/verify-report.sh"
chmod 644 -- "$LAB/events.log"

header "created"
printf '  %s\n' "$LAB/events.log" "$LAB/verify-report.sh"
header "run this next"
printf '  cd %s\n' "$LAB"
printf "  date '+Report generated %%F %%T' > report.txt\n"
printf 'then append the four measured lines and verify with ./verify-report.sh\n'
printf 'the fixture has 12 lines: 8 status=ok and 4 status=denied.\n'
