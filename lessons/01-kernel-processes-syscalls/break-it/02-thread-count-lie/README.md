# Case 02 — the thread counter counts the wrong thing

**Path:** `/tmp/linux-security-lab/01-break-it/02-thread-count-lie/`

`count-threads.sh <pid>` runs `ps -eLf | grep -c "$pid"`. For the service tree it
reports 8 threads, but the Python process creates 4 workers plus its main thread.

## Inspect first

```bash
cd /tmp/linux-security-lab/01-break-it/02-thread-count-lie
./start.sh
cat svc.pid child.pid
./count-threads.sh "$(cat child.pid)"
ps -o pid,nlwp,comm -p "$(cat child.pid)"
```

## Answer before fixing

1. What does `ps -eLf` print for a multi-threaded process?
2. Why does `grep -c "$pid"` overcount?
3. What command reads the kernel's actual thread count for one PID?

## Fix and verify

Rewrite `count-threads.sh` to use `ps -o nlwp= -p "$pid"` (or
`ls /proc/"$pid"/task | wc -l`). Run it again; it should match `nlwp`.

<details><summary>Reveal the expected end state</summary>

```bash
ps -o nlwp= -p "$pid" | tr -d ' '
```

`-eLf` prints one line per **thread**, but the grep also matches the PID in unrelated
fields and counts the wrapper. The kernel's authoritative count is
`/proc/<pid>/task` (one directory per thread) or `nlwp` from `ps`. Expect 5 for the
Python tree (main + 4 workers), not 8.

</details>
