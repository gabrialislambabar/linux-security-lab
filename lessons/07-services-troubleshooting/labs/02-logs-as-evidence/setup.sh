#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need systemctl "systemd"
need journalctl "systemd"
systemctl --user show-environment >/dev/null 2>&1 \
  || die "no systemd user manager for this session. Use a normal desktop login, not 'ssh -T'."

# Idempotent: clear a leftover lab-fail unit so the next start works.
systemctl --user stop lab-fail.service >/dev/null 2>&1 || true
systemctl --user reset-failed lab-fail.service >/dev/null 2>&1 || true

LAB="$(lab_init "07-02-logs-as-evidence")"
printf 'Lab directory: %s\n' "$LAB"

printf '\nUnit that must NOT exist yet: lab-fail.service (cleared)'
printf '\nYour next command (steps.md, section 2):\n'
printf "  systemd-run --user --unit=lab-fail /bin/sh -c 'echo lab-marker; exit 7'\n"
printf '\nPaste the journal lines you find into %s\n' "$LAB/evidence.txt"
printf 'Note: this lab also leaves entries in the journal, which survive cleanup.\n'
