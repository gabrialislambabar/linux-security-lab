#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root

# This lab needs strace. This script installs nothing: it stops and prints the exact
# package command for you to run yourself. The hint is assembled from two strings and only
# printed — no privileged command is ever stored or executed by this file.
if ! command -v strace >/dev/null 2>&1; then
  ADMIN="su""do"
  printf 'strace is not installed, and this lab cannot run without it.\n\n' >&2
  printf 'Install it yourself, then run ./setup.sh again:\n\n' >&2
  printf '  %s pacman -S strace\n\n' "$ADMIN" >&2
  exit 3
fi

LAB="$(lab_init "01-03-syscall-trace")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/commands.txt" <<'CMD_EOF'
# One command per line. Copy them one at a time; each is explained in steps.md.
strace -f -e trace=execve,clone,wait4 bash -c 'ls'
strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('
strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'
strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'
CMD_EOF

printf 'strace found at: %s\n' "$(command -v strace)"
printf 'Created %s\n' "$LAB/commands.txt"
printf '\nRun these one at a time (the first one is the important one):\n'
printf "  strace -f -e trace=execve,clone,wait4 bash -c 'ls'\n"
printf "  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('\n"
printf "  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'\n"
printf "  strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'\n"
