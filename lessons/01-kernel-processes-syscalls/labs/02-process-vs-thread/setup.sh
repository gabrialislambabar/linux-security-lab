#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "01-02-process-vs-thread")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/threads.py" <<'PY_EOF'
"""One process, four worker threads, all sleeping so you can inspect them."""
import os
import threading
import time


def sleeper(name):
    print("%s tid=%s" % (name, threading.get_native_id()), flush=True)
    time.sleep(300)


def main():
    print("pid=%s" % os.getpid(), flush=True)
    workers = [threading.Thread(target=sleeper, args=("worker-%d" % i,)) for i in range(4)]
    for w in workers:
        w.start()
    for w in workers:
        w.join()


if __name__ == "__main__":
    main()
PY_EOF

cat > "$LAB/start.sh" <<'SH_EOF'
#!/usr/bin/env bash
# Starts threads.py in the background and records its PID. Tier 1: writes only here.
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v python3 >/dev/null 2>&1; then
  printf 'python3 is missing. Use the fallback in steps.md (nothing is installed for you).\n' >&2
  exit 3
fi
nohup python3 threads.py > threads.log 2>&1 &
printf '%s\n' "$!" > threads.pid
sleep 0.5
printf 'started pid %s\n' "$(cat threads.pid)"
SH_EOF
chmod +x "$LAB/start.sh"

printf 'Created %s\n' "$LAB/threads.py"
printf 'Created %s\n' "$LAB/start.sh"
printf '\nNext:\n'
printf '  bash %s/start.sh\n' "$LAB"
printf '  P=$(cat %s/threads.pid)\n' "$LAB"
printf 'Stop it later with:  kill "$P"   (or ./cleanup.sh)\n'

if ! command -v python3 >/dev/null 2>&1; then
  warn "python3 is not installed; lab steps 3-9 will not work — use the fallback in steps.md"
fi
