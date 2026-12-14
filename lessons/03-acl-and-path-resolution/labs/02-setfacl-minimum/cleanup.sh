#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

# Same guard as setup.sh: lab_cleanup must only ever touch the container's /tmp.
if [[ ! -f /lab/README.md ]]; then
  say "Tier 2 cleanup runs inside the container. Start the lab with:"
  say "  ./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/labs/02-setfacl-minimum"
  exit 3
fi
lab_cleanup "03-02-setfacl-minimum"
say "alice/bob were created inside the container only; they vanish with the container."
