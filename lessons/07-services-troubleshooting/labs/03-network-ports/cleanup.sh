#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

LAB="$(lab_path "07-03-network-ports")"

if [[ -r "$LAB/server.pid" ]]; then
  pid="$(cat "$LAB/server.pid")"
  cmdline=""
  # Kill only if that PID is still our http.server: PIDs get reused.
  [[ -r "/proc/$pid/cmdline" ]] && cmdline="$(tr '\0' ' ' <"/proc/$pid/cmdline")" || true
  if [[ "$cmdline" == *http.server* ]]; then
    kill "$pid" 2>/dev/null || true
    say "Stopped python3 http.server (pid $pid)"
  else
    say "Nothing to stop at pid $pid (already gone or reused)"
  fi
fi

lab_cleanup "07-03-network-ports"
