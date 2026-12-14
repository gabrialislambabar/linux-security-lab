#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "Tier 2 cleanup runs inside the container. Start the cases with:"
  say "  ./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/break-it"
  exit 3
fi
lab_cleanup "03-break-it"
say "All three cases, including every fix you made, are gone. Rerun setup.sh to replant."
