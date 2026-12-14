#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"
rm -f /etc/sudoers.d/90-lab
lab_cleanup "04-02-sudoers"
