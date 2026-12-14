#!/usr/bin/env bash
# tier: 3
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
systemctl --user show-environment >/dev/null 2>&1 || \
  die "no systemd user manager; run this from a desktop login"
systemctl --user stop lab-limited.service >/dev/null 2>&1 || true
systemctl --user reset-failed lab-limited.service >/dev/null 2>&1 || true

LAB="$(lab_init "08-04-controlled")"
printf 'Lab directory: %s\n' "$LAB"
printf 'Start a transient user service with CPU and memory limits from steps.md.\n'
printf 'Then read the limits back from systemd, not from the command you typed.\n'
