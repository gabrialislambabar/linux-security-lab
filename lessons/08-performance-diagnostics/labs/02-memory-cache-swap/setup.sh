#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "08-02-memory")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/allocate.py" <<'PY'
import os, time
chunk = bytearray(100 * 1024 * 1024)  # 100 MiB, touched below
for i in range(0, len(chunk), 4096):
    chunk[i] = 1
print("pid", os.getpid(), "allocated 100 MiB; sleeping 10 s", flush=True)
time.sleep(10)
print("releasing", flush=True)
PY
chmod 644 "$LAB/allocate.py"

printf 'Created %s/allocate.py (100 MiB for 10 s).\n' "$LAB"
printf 'Record memory before, during, and after. Watch Available, not Free.\n'
printf '  free -h\n'
printf "  grep -E 'MemTotal|MemFree|MemAvailable|^Cached|SwapTotal|SwapFree' /proc/meminfo\n"
