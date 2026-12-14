#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "01-01-inventory")"
printf 'Lab directory: %s\n' "$LAB"

SHEET="$LAB/inventory-sheet.md"
cat > "$SHEET" <<'SHEET_EOF'
# Inventory sheet — Lab 01

Fill in every "your value" cell with the exact string the command printed.
Do not round, reformat, or convert units.

| # | What | Command | Your value |
|---|---|---|---|
| 1 | Kernel release | `uname -r` | |
| 2 | Full kernel identification | `uname -a` | |
| 3 | CPU model (from the hardware) | `lscpu`, line `Model name:` | |
| 4 | Logical CPUs | `nproc` | |
| 5 | MemTotal (kernel-reported) | `grep MemTotal /proc/meminfo` | |
| 6 | Online memory (firmware view) | `lsmem --summary` | |
| 7 | CPU max MHz (hardware/firmware) | `lscpu`, line `CPU max MHz:` | |
| 8 | CPU current MHz (kernel-computed) | `grep -m1 'cpu MHz' /proc/cpuinfo` | |

Rows 7 and 8 are a pair: the same CPU frequency, one value from the hardware and one
computed by the kernel. Put both numbers next to each other and write one sentence
explaining why they are different.
SHEET_EOF

printf 'Created %s\n' "$SHEET"
printf '\nRun these one at a time (all read-only), and fill the sheet:\n'
printf '  uname -r\n'
printf '  uname -a\n'
printf '  lscpu\n'
printf '  nproc\n'
printf '  lsmem --summary\n'
printf '  grep MemTotal /proc/meminfo\n'
printf '  grep -c ^processor /proc/cpuinfo\n'
printf "  grep -m1 'cpu MHz' /proc/cpuinfo\n"
printf '\nWhen the sheet is full: ./cleanup.sh\n'
