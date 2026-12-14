#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "09-04-health-report")"
printf 'Lab directory: %s\n' "$LAB"
cd "$LAB"

cat > system-health.sh <<'EOF'
#!/usr/bin/env bash
# Linux System Health Report — complete the TODO and test the failure path.
set -euo pipefail

OUT="${1:-reports/system-health.txt}"
mkdir -p "$(dirname "$OUT")"

{
  echo "========== SYSTEM HEALTH REPORT =========="
  echo
  echo "Hostname: $(hostname)"
  echo "Kernel: $(uname -r)"
  echo "Uptime: $(uptime -p)"
  echo
  echo "========== CPU INFORMATION =========="
  lscpu | sed -n '1,12p'
  echo
  echo "========== MEMORY USAGE =========="
  free -h
  echo
  echo "========== DISK USAGE =========="
  # TODO: if df is missing, print "df unavailable" and keep going.
  df -h --output=source,size,used,avail,pcent,target | head -10
  echo
  echo "========== TOP PROCESSES =========="
  ps aux --sort=-%mem | head -6
  echo
  echo "========== TIMESTAMP =========="
  date -Is
} | tee "$OUT"
EOF
chmod 755 system-health.sh

# A PATH with every tool the report needs except df, to test the failure path.
mkdir -p shim
for t in bash hostname uname uptime lscpu free ps date tee mkdir dirname sed head; do
  p="$(command -v "$t" 2>/dev/null || true)"
  [[ -n "$p" ]] && ln -sf "$p" "shim/$t"
done

printf 'Created %s/system-health.sh and a shim/ without df.\n' "$LAB"
printf 'Run the report normally, then with PATH=%s/shim to force the failure.\n' "$LAB"
