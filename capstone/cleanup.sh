#!/usr/bin/env bash
# Remove only /tmp/capstone, and only if this lab created it.
set -euo pipefail

WORK="${CAPSTONE_DIR:-/tmp/capstone}"
if [[ -e "$WORK" && -f "$WORK/.capstone-lab" ]]; then
  rm -rf -- "$WORK"
  printf 'Removed %s\n' "$WORK"
else
  printf 'Nothing to remove at %s (or no .capstone-lab marker)\n' "$WORK"
fi
