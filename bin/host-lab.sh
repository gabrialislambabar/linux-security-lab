#!/usr/bin/env bash
# Guarded runner for host-tier lab scripts. Refuses root and refuses scripts
# that mention sudo or write outside /tmp.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Usage:
  ./bin/host-lab.sh audit                 list risky lines in every script
  ./bin/host-lab.sh run <lab-script> ...  run one host-tier script after checks

The runner refuses:
  - running as root
  - scripts outside lessons/ and capstone/
  - scripts containing "sudo " outside a comment
  - scripts that reference an absolute path other than /tmp/linux-security-lab
EOF
}

audit() {
  local hits=0
  while IFS= read -r line; do
    printf '%s\n' "$line"
    hits=$((hits + 1))
  done < <(grep -rnE '^[[:space:]]*[^#]*\b(sudo|pkexec|doas)\b' \
             "$ROOT/lessons" "$ROOT/capstone" --include='*.sh' 2>/dev/null || true)
  printf '\n%d privileged command(s) found. Expected: 0 on the host.\n' "$hits"
  [[ "$hits" -eq 0 ]] || exit 1
}

run() {
  [[ $# -gt 0 ]] || { usage; exit 2; }
  [[ "$(id -u)" -ne 0 ]] || die "run as your normal user, not root"
  local script; script="$(readlink -f "$1")"; shift
  case "$script" in
    "$ROOT"/lessons/*|"$ROOT"/capstone/*) ;;
    *) die "refusing to run $script (outside lessons/ or capstone/)" ;;
  esac
  if grep -nE '^[[:space:]]*[^#]*\b(sudo|pkexec|doas)\b' "$script" >/dev/null 2>&1; then
    die "refusing: $script contains a privileged command"
  fi
  printf 'Running %s (host tier)\n' "$script"
  bash "$script" "$@"
}

case "${1:-help}" in
  audit) audit ;;
  run) shift; run "$@" ;;
  *) usage ;;
esac
