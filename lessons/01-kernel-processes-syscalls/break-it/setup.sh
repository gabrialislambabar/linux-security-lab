#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "01-break-it")"
printf 'Lab directory: %s\n' "$LAB"

C1="$LAB/01-zombie-process"
C2="$LAB/02-thread-count-lie"
C3="$LAB/03-proc-parser-bug"
mkdir -p "$C1" "$C2" "$C3"

# --- Case 01: a parent that never collects its child's exit status ---------------
cat > "$C1/parent.py" <<'PY_EOF'
"""Supervisor fixture: forks a worker, then sleeps forever without waiting."""
import os
import time

HERE = os.path.dirname(os.path.abspath(__file__))

pid = os.fork()
if pid == 0:
    os._exit(0)                      # worker finishes immediately
with open(os.path.join(HERE, "parent.pid"), "w") as fh:
    fh.write(str(os.getpid()) + "\n")
print("parent pid", os.getpid(), "worker pid", pid, flush=True)
time.sleep(300)
PY_EOF
cat > "$C1/teammate-note.txt" <<'TXT_EOF'
From: ops
"our supervisor looks fine in top, no cpu, no memory. the worker always finishes in
milliseconds. ignore the extra line in ps, it's cosmetic."
TXT_EOF

# --- Case 02: a thread counter that counts ps rows instead of threads ------------
cat > "$C2/threads.py" <<'PY_EOF'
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
cat > "$C2/svc.sh" <<'SH_EOF'
#!/usr/bin/env bash
# The "service": a wrapper that owns one worker process.
set -u
cd "$(dirname "$0")"
python3 threads.py &
printf '%s\n' "$!" > child.pid
wait
SH_EOF
cat > "$C2/start.sh" <<'SH_EOF'
#!/usr/bin/env bash
# Start the service in the background and record both PIDs.
set -u
cd "$(dirname "$0")"
nohup bash svc.sh > svc.log 2>&1 &
printf '%s\n' "$!" > svc.pid
sleep 0.5
printf 'service pid %s, worker pid %s\n' "$(cat svc.pid)" "$(cat child.pid 2>/dev/null || echo unknown)"
SH_EOF
cat > "$C2/count-threads.sh" <<'SH_EOF'
#!/usr/bin/env bash
# Monitoring helper used by the on-call dashboard. usage: count-threads.sh <pid>
set -u
pid="${1:-}"
if [[ -z "$pid" ]]; then
  echo "usage: count-threads.sh <pid>" >&2
  exit 2
fi
count="$(ps -eLf | grep -c "$pid")"
printf 'pid %s: %s thread(s)\n' "$pid" "$count"
SH_EOF

# --- Case 03: a /proc parser that reads by position instead of by key ------------
cat > "$C3/parse-proc.sh" <<'SH_EOF'
#!/usr/bin/env bash
# Reads /proc-style files for the metrics collector.
# usage: parse-proc.sh meminfo <file> | parse-proc.sh cmdline <file>
set -u
mode="${1:-}"
file="${2:-}"
if [[ -z "$mode" || -z "$file" ]]; then
  echo "usage: parse-proc.sh meminfo|cmdline <file>" >&2
  exit 2
fi
case "$mode" in
  meminfo)
    total="$(sed -n '1p' "$file" | awk '{print $2}')"
    echo "MemTotal: $((total / 1024)) MiB"
    ;;
  cmdline)
    echo "args: $(cat "$file")"
    ;;
  *)
    echo "unknown mode: $mode" >&2
    exit 2
    ;;
esac
SH_EOF
cat > "$C3/sample-meminfo.txt" <<'MI_EOF'
DirectMap1G:     2097152 kB
MemTotal:       16310504 kB
MemFree:          412336 kB
MemAvailable:    3421180 kB
Buffers:          123456 kB
Cached:          5234567 kB
SwapTotal:       8388608 kB
SwapFree:        8388608 kB
MI_EOF
printf '/usr/bin/python3\0threads.py\0100\0' > "$C3/sample-cmdline"

chmod +x "$C1"/parent.py "$C2"/start.sh "$C2"/svc.sh "$C2"/count-threads.sh "$C3"/parse-proc.sh

printf '\n%-28s %-58s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-28s %-58s %s\n' "01-zombie-process" "$C1" "a Z row in ps that nobody can kill"
printf '%-28s %-58s %s\n' "02-thread-count-lie" "$C2" "count-threads.sh reports 8 for a 1+5 thread tree"
printf '%-28s %-58s %s\n' "03-proc-parser-bug" "$C3" "MemTotal comes out as 2048 MiB"
printf '\nRead each case README, answer the three questions, then change the files in %s.\n' "$LAB"
printf 'Reset everything with ./cleanup.sh then ./setup.sh again.\n'
