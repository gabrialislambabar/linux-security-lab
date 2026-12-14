#!/usr/bin/env bash
# tier: 2
# Score the capstone without revealing the expected values.
set -euo pipefail

WORK="${CAPSTONE_DIR:-/tmp/capstone}"
KEY="$WORK/answer-key.tsv"
HOST_MODE=0
[[ "${1:-}" == "--host" ]] && HOST_MODE=1

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
fail_msg() { printf '  %-4s %-36s FAIL — %s\n' "$1" "$2" "$3"; }

[[ -f "$KEY" ]] || die "no answer key at $KEY; run generate.sh first"
[[ -r "$KEY" ]] || die "answer key is not readable; run: sudo $0"
[[ "$(stat -c %a "$KEY")" == "600" ]] || die "answer key permissions are not 600"

total=0; passed=0
while IFS=$'\t' read -r id rel eowner egroup emode acl; do
  [[ -n "$id" ]] || continue
  total=$((total + 1))
  path="$WORK/$rel"
  reason=""

  if [[ ! -e "$path" ]]; then
    reason="path is missing"
  else
    aowner="$(stat -c %U -- "$path")"
    agroup="$(stat -c %G -- "$path")"
    amode="$(stat -c %a -- "$path")"

    if [[ "$aowner" != "$eowner" ]]; then
      reason="owner is wrong"
    elif [[ "$agroup" != "$egroup" ]]; then
      reason="group is wrong"
    elif [[ "$amode" != "$emode" ]]; then
      reason="mode is not the minimum required"
    elif [[ -n "$acl" ]]; then
      IFS=: read -r _kind auser aperms <<< "$acl"
      actual_acl="$(getfacl -cp -- "$path" 2>/dev/null \
        | awk -F: -v u="$auser" '$1=="user" && $2==u {print $3}')"
      amask="$(getfacl -cp -- "$path" 2>/dev/null | awk -F: '$1=="mask" {print $3}')"
      emask="${emode: -2:1}"
      case "$emask" in
        7) emask="rwx" ;;
        6) emask="rw-" ;;
        5) emask="r-x" ;;
        4) emask="r--" ;;
        0) emask="---" ;;
        *) emask="" ;;
      esac
      if [[ "$actual_acl" != "$aperms" ]]; then
        reason="named ACL entry is broader than required"
      elif [[ -n "$amask" && "$amask" != "$emask" ]]; then
        reason="ACL mask is broader than required"
      fi
    fi
  fi

  if [[ -z "$reason" ]]; then
    printf '  %-4s %-36s PASS\n' "$id" "$rel"
    passed=$((passed + 1))
  else
    fail_msg "$id" "$rel" "$reason"
  fi
done < "$KEY"

# A world-writable regular file is never part of the minimum fix.
extras=0
while IFS= read -r f; do
  printf '  EXTRA %-34s FAIL — unexpected world-writable file\n' "${f#"$WORK"/}"
  extras=$((extras + 1))
done < <(find "$WORK" -type f -perm -0002 ! -name '.capstone-lab' ! -name 'answer-key.tsv' -print)

printf '\nScore: %d/%d' "$passed" "$total"
[[ "$extras" -gt 0 ]] && printf ' (+%d unexpected world-writable file(s))' "$extras"
printf '\n'
if [[ "$passed" -eq "$total" && "$total" -gt 0 && "$extras" -eq 0 ]]; then
  printf 'PASS. Now write why each fix was the minimum in explanations.md.\n'
  exit 0
fi
printf 'Not yet. Re-read cases.md, inspect the failing path, and change one thing.\n'
exit 1
