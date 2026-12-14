#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "08-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"

C1="$LAB/01-memory-hog"; mkdir -p "$C1"
cat > "$C1/hog.sh" <<'EOF'
#!/usr/bin/env bash
timeout 20 python3 -c 'a = bytearray(300 * 1024 * 1024); print("holding 300 MiB", flush=True); import time; time.sleep(15)'
EOF
chmod 755 "$C1/hog.sh"

C2="$LAB/02-io-hog"; mkdir -p "$C2"
cat > "$C2/hog.sh" <<'EOF'
#!/usr/bin/env bash
cd "$(dirname "$0")"
timeout 20 dd if=/dev/zero of=io.bin bs=1M count=400 conv=fdatasync status=none
EOF
chmod 755 "$C2/hog.sh"

C3="$LAB/03-cpu-hog"; mkdir -p "$C3"
cat > "$C3/hog.sh" <<'EOF'
#!/usr/bin/env bash
timeout 20 bash -c 'while :; do :; done'
EOF
chmod 755 "$C3/hog.sh"

printf '%-20s %-48s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-20s %-48s %s\n' "01-memory-hog" "$C1/hog.sh" "available memory falls, possibly swap"
printf '%-20s %-48s %s\n' "02-io-hog" "$C2/hog.sh" "bo/wa rise, load may rise without CPU"
printf '%-20s %-48s %s\n' "03-cpu-hog" "$C3/hog.sh" "one CPU busy, load rises"
printf '\nRun one at a time. Read its README, measure, then clean up before the next.\n'
