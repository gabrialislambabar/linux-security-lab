#!/usr/bin/env bash
# Container entry point for the capstone. Nothing on the host changes.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "${1:-}" == "--host" ]]; then
  bash "$ROOT/capstone/generate.sh" --host
  printf '\nFix the cases, then run: bash capstone/self-check.sh --host\n'
  exit 0
fi

if ! command -v podman >/dev/null 2>&1 && ! command -v docker >/dev/null 2>&1; then
  printf 'No podman/docker. Use: bash capstone/generate.sh --host\n' >&2
  exit 3
fi

exec "$ROOT/bin/sandbox.sh" run bash /lab/capstone/start.sh
