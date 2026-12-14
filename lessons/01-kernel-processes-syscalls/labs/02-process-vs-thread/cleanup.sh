#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

LAB="$(lab_path "01-02-process-vs-thread")"
if [[ -f "$LAB/threads.pid" ]]; then
  pid="$(cat "$LAB/threads.pid" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]]; then
    kill "$pid" 2>/dev/null || true
    printf 'Stopped process %s\n' "$pid"
  fi
fi
lab_cleanup "01-02-process-vs-thread"
