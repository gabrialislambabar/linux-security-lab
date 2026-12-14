# Lab 02 — One Process, Four Threads

**Tier:** 1 · **Time:** 20–30 min · **Outcome:** you can distinguish a process from a thread
and show both on screen with `/proc` and `ps`.

## Predict

Write your answers in `notes.md` before running anything:

1. A Python program starts four worker threads. How many rows will `ps -eLf` show for it —
   one, four, or five?
2. How many PIDs will `ls /proc/<pid>/task` list?
3. If two threads write into the same variable, do they see each other's writes? Do two
   separate processes?
4. What will `pstree -p <pid>` draw for a multi-threaded process: extra child processes, or
   something in braces?

## Run

Run every command from this lab's directory
(`lessons/01-kernel-processes-syscalls/labs/02-process-vs-thread/`), except the ones that
name `/tmp` paths — those you can run anywhere.

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/01-02-process-vs-thread`, then `Created`
twice (for `threads.py` and `start.sh`), then the two commands to run next. Exit status `0`.

If it fails: `ERROR: run this as your normal user, not root` — you are root; run it as
yourself. `WARNING: python3 is not installed` — skip to "If python3 is missing" at the end of
this section; do not install anything.

### 2. Start the four-thread process

```bash
bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
```

Expected: exactly one line, `started pid <digits>` (for example `started pid 241939`), exit
status `0`. The process now sleeps for 300 seconds.

What can go wrong: `python3 is missing` with exit status `3` — use the fallback. If the line
never appears, check
`cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.log`; a Python traceback there
means the script was edited.

### 3. Remember the PID in a shell variable

```bash
P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.pid)
```

Expected: no output at all. That is success — the PID is now in `$P`.

What can go wrong: `No such file or directory` means step 2 never ran. If later commands show
an empty PID column, your shell lost the variable (you opened a new terminal): re-run this
line. Verify with `echo "$P"` — it must print one number.

### 4. Threads share one PID

```bash
ps -Lf -p "$P"
```

Expected: a header line, then **five** rows. The `PID` column is identical on all five rows;
`LWP` (light-weight process = thread id) differs on every row; `NLWP` is `5`; `CMD` is
`python3 threads.py` on all five.

What can go wrong: one row only means `threads.py` fell back to sequential execution — check
`cat .../threads.log` for a traceback. Six rows means an old copy is still running; run
`./cleanup.sh` and start again.

### 5. The cheap summary line

```bash
ps -o pid,ppid,nlwp,comm -p "$P"
```

Expected: header plus one row — same `PID`, the `PPID` of your shell session, `NLWP` = `5`
(that is the thread count), `COMMAND` = `python3`.

What can go wrong: `NLWP` of `1` means you are looking at a single-threaded process: re-check
`$P` with `echo "$P"`.

### 6. The tree view

```bash
pstree -p "$P"
```

Expected: `python3(<pid>)` followed by four entries in **braces**,
e.g. `python3(241939)-+-{python3}(241941)`, `|-{python3}(241942)`, `|-{python3}(241943)`,
`` `-{python3}(241944) ``. Braces mean "thread of this process", not "child process".

What can go wrong: if you see a plain `python3(1234)` with nothing under it, this `pstree`
build was told not to show threads; use step 7 instead, it is authoritative.

### 7. The kernel's own list of tasks

```bash
ls /proc/$P/task
```

Expected: **five** numbers, one per line. One of them equals `$P` (the main thread); the
other four are the worker TIDs you saw in the `LWP` column.

What can go wrong: `No such file or directory` means the process exited (300 s passed, or you
killed it) — re-run steps 2 and 3.

### 8. Same thread group, different task ids

```bash
grep -H -E '^(Tgid|Pid):' /proc/$P/task/*/status
```

Expected: ten lines in five pairs. Every `Tgid:` is the **same** number (equal to `$P`) —
that is the thread group, i.e. the process. Every `Pid:` is **different** — each thread has
its own id inside the group.

What can go wrong: `Tgid` values that differ mean you are looking at several processes, not
threads: re-check `$P`.

### 9. Threads share one address space

```bash
sha256sum /proc/$P/task/*/maps
```

Expected: **five identical hashes** (five different file names, same hex digest). All threads
of a process share one memory map, so there is only one `/maps` to read, five times.

What can go wrong: five different hashes would mean five separate address spaces — that is
what separate processes look like, not threads. `Permission denied` means you are reading
another user's process; use your own `$P`.

### 10. Stop it

```bash
kill "$P"
```

Expected: no output, exit status `0`. One `kill` ends the whole process, all five threads.

What can go wrong: `No such process` means it already ended (the 300 s sleep expired, or
cleanup ran). That is harmless.

### 11. Confirm it is gone

```bash
ps -p "$P"
```

Expected: the header line `PID TTY TIME CMD` and **no** data rows. Exit status `1` is
expected here (`ps` returns 1 when it found nothing).

What can go wrong: a row still listed means the sleep has not been interrupted — repeat step
10 and check `kill -0 "$P"` returns an error.

## Observe

Write these four lines in `notes.md`, with your real numbers:

- 1 PID, 5 TIDs: `$P` plus the four `LWP` values.
- `NLWP` = 5 is the thread count; `/proc/$P/status` shows `Threads: 5`.
- `{python3}` in `pstree` = threads, not children.
- Five identical `/maps` hashes = one address space, one process.

Contrast with real processes: run `ps -e -o pid,ppid,nlwp,comm | head -20` and find a pair
where one PID is the parent of another. Two PIDs, two address spaces, two `maps` files — that
is the difference you are proving.

## Explain it back

1. `ps -eLf` prints five rows for one program. Which column is the process and which is the
   thread? Why does the kernel need both numbers?
2. What would a thread *not* be able to do if it were a process instead? (Name two things
   threads share.)
3. In one sentence: why does `kill` on the PID stop all five threads at once?

## What breaks if I change this?

- If `threads.py` used `os.fork()` four times instead of threads, how many rows would
  `ps -eLf` show, and where would `pstree` put the children? Predict, then try it in
  `/tmp` — nothing in the lab directory is needed.
- If one thread crashed with an unhandled exception, would the process exit? Look at
  `Thread.join()` and the daemon flag in the Python docs before answering.
- If you removed the `time.sleep(300)` and the workers returned immediately, which of the
  commands above would still show five rows, and why?

### If python3 is missing

Do not install anything. Instead observe an existing multi-threaded process:

```bash
ps -eo pid,nlwp,comm --sort=-nlwp | head
```

Expected: the process with the highest `NLWP` (the `nlwp` column) is a real multi-threaded
program running on your machine — browsers and terminal emulators are usually at the top.
Answer the same questions for that process, using its PID instead of `$P`:
`ls /proc/<pid>/task`, `pstree -p <pid>`, and the two `grep`/`sha256sum` commands. Write in
`notes.md` that you used the fallback and cite the `NLWP` value you found.

## Clean up

```bash
./cleanup.sh
```

Expected: `Stopped process <digits>` (if it was still running) and
`Removed /tmp/linux-security-lab/01-02-process-vs-thread`.
