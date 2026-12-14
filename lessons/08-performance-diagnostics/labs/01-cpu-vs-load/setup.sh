#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "08-01-cpu-vs-load")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/burn.sh" <<'EOF'
#!/usr/bin/env bash
# Burn one CPU for 15 seconds, then exit.
timeout 15 bash -c 'while :; do :; done'
EOF
chmod 755 "$LAB/burn.sh"

printf 'Created %s/burn.sh (one CPU, 15 s maximum).\n' "$LAB"
printf 'Record idle numbers first, then run two burners and record again.\n'
printf '  cat /proc/loadavg\n'
printf '  vmstat 1 5\n'
printf '  ps aux --sort=-%%cpu | head -6\n'
