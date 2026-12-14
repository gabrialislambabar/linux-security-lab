#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need systemctl "systemd"
need journalctl "systemd"
# The user manager must answer. show-environment is the cheapest read-only probe.
systemctl --user show-environment >/dev/null 2>&1 \
  || die "no systemd user manager for this session. Run this from a normal desktop
login (not 'ssh -T' or a bare TTY) and retry."

# Idempotent: a previous attempt may have left lab-anatomy behind.
systemctl --user stop lab-anatomy.service >/dev/null 2>&1 || true
systemctl --user reset-failed lab-anatomy.service >/dev/null 2>&1 || true

LAB="$(lab_init "07-01-unit-anatomy")"
printf 'Lab directory: %s\n' "$LAB"

printf '\nUnit that must NOT exist yet: lab-anatomy.service (cleared)'
printf '\nNothing else was created. Your next command (steps.md, section 2):\n'
printf '  systemd-run --user --unit=lab-anatomy sleep 120\n'
printf '\nWrite the four fields you find into %s\n' "$LAB/anatomy.txt"
printf 'Remove the unit and directory afterwards:\n  ./cleanup.sh\n'
