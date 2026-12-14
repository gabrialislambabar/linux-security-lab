#!/usr/bin/env bash
# tier: 2
# Runs inside the disposable container as root.
set -euo pipefail

if [[ ! -f /lab/README.md ]]; then
  printf 'This script runs inside the container. Use ./capstone/run.sh on the host.\n' >&2
  exit 3
fi

bash /lab/capstone/generate.sh

cat <<'EOF'

== Capstone ready ==

You are about to become the unprivileged auditor.
Inspect and fix the tree at /tmp/capstone. The answer key is root-only.

  sudo ls -laR /tmp/capstone
  sudo find /tmp/capstone -printf '%M %u:%g %p\n'
  sudo getfacl /tmp/capstone/srv/app/report.txt 2>/dev/null || true

Apply the minimum fix, then score:

  sudo /tmp/capstone/self-check.sh

Type `exit` when finished. The container and everything in it will be removed.

EOF

exec su - auditor
