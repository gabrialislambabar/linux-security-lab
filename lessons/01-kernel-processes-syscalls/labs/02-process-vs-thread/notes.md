# Lab 02 — Process vs thread notes

> **Key result:** one process with **5 threads** (1 main + 4 workers). All five rows share
> one PID; each thread has its own LWP/TID; `NLWP = 5`.

## Predict

### 1. A Python program starts four worker threads. How many rows will `ps -eLf` show for it — one, four, or five?

**Answer: 5 rows.**

`ps` (process status) shows currently running processes: which are running, their owner, PID,
resource use, thread count, and the command that started them.

| Flag | Meaning |
| --- | --- |
| `-e` | display all processes |
| `-L` | display threads (LWP = lightweight process) |
| `-f` | full-format listing |

Evidence:

```bash
ps -eLf | grep '[p]ython3 threads.py' | wc -l
5
```

`ps -Lf -p "$P"` also shows five rows (full output in the Run log, step 4). Five rows =
**one process with five threads**: the main thread plus four worker threads. All rows share
the same PID, and `NLWP` shows `5`.

#### Command notes

**`ps -eLf | grep '[p]ython3 threads.py' | wc -l`**

1. `ps -eLf` — list every process and its threads.
   - `ps`: process information
   - `-e`: all processes
   - `-L`: individual threads (Lightweight Processes)
   - `-f`: full-format listing
2. `|` — pipe: sends stdout from the left command to stdin of the right command.
3. `grep '[p]ython3 threads.py'` — filter for that Python interpreter and script.
   - `[p]ython3` is a regex trick: `grep 'python3 threads.py'` would also match grep's own
     command line. Writing `[p]ython3` matches the text without matching its own process.
4. `| wc -l` — count the matching lines with the word-count utility.

**`ps -Lf -p "$P"`**

| Part | Meaning |
| --- | --- |
| `ps` | display process information |
| `-L` | display individual threads of the selected process |
| `-f` | full-format information |
| `-p` | select a process by PID |
| `"$P"` | expand shell variable `P` and pass its value as the PID |

For example, with `P=1234`: bash expands `$P` → `ps` receives `-p 1234` → it selects that
process → `-L` shows its threads → `-f` adds details.

### 2. How many PIDs will `ls /proc/<pid>/task` list?

**Answer: 5 entries**, one per thread: the main thread + four worker threads.

| Component | Meaning |
| --- | --- |
| `ls` | lists the contents of a directory |
| `/proc` | virtual filesystem with process and kernel/system information |
| `<pid>` | placeholder for a numeric PID (replace it with a real PID) |
| `/task` | directory containing the threads belonging to that process |

- The main thread's **TID equals the process PID**.
- The other four entries are the worker-thread TIDs.
- These are threads, **not child processes**. A child process has its own PID and appears at
  `/proc/<childpid>`.

### 3. If two threads write into the same variable, do they see each other's writes? Do two separate processes?

**Answer:** Threads in the same process **do see each other's writes** to shared variables by
default. Separate processes **do not** see each other's writes unless they explicitly set up
shared memory/IPC.

1. **Why threads see each other's writes**
   - A process has one virtual address space (`mm_struct`), shared by all threads.
   - `/proc/PID/task/TID/maps` shows identical mappings and permissions for every thread.
   - If Thread A updates a global variable, Thread B sees the change.
   - **Catch:** each thread has its own private **stack** for local variables. Two threads
     writing the same variable without a lock/mutex can race and corrupt data.
2. **Why separate processes are isolated**
   - Each process has its own `mm_struct` and virtual address space.
   - The **MMU** translates virtual to physical addresses via page tables and enforces
     read/write/execute permissions, so Process A cannot directly touch Process B's memory.
3. **Intentional sharing**
   - Processes use IPC / shared memory:
     - `shm_open()` creates or opens a named shared-memory object.
     - `mmap()` maps it into each process's address space, so different virtual addresses
       point to the same physical pages.

| Term | Meaning |
| --- | --- |
| MMU | CPU hardware translating virtual to physical addresses and enforcing permissions |
| `mm_struct` | kernel memory blueprint; shared by threads, separate per process |
| `mmap()` | map a file, device, or shared-memory region into a process's address space |
| `shm_open()` | create/open named shared RAM for unrelated processes |
| mutex / lock | allows only one thread to modify a shared variable at a time |

### 4. What will `pstree -p <pid>` draw for a multi-threaded process: extra child processes, or something in braces?

**Answer: names in `{curly braces}`** — not extra child processes.

```text
python3(1597431)─┬─{python3}(1597433)
                 ├─{python3}(1597434)
                 ├─{python3}(1597435)
                 └─{python3}(1597436)
```

`pstree` shows processes as a tree. It helps spot parent–child relationships, adopted/orphan
processes, and threads vs processes.

- **Child process (no braces):** created by `fork()`, separate PID, isolated memory.
- **Thread (`{braces}`):** runs inside one process, has its own TID, and shares the process's
  memory with other threads.

So `1597433`–`1597436` are threads inside the single `python3` process `1597431`.

## Explain it back

### 1. `ps -eLf` prints five rows for one program. Which column is the process and which is the thread? Why does the kernel need both numbers?

| Column | Meaning |
| --- | --- |
| `PID` | the process (same `1893530` in all five rows) |
| `LWP` | the thread ID (unique per row) |
| `NLWP` | number of threads (`5`) |

- Row 1: `LWP` `1893530` equals the PID → **main thread**.
- Rows 2–5: `LWP` `1893532`–`1893535` → **four worker threads**.

The kernel needs both:

1. **PID** groups threads that share memory, resources, and owner.
2. **LWP/TID** lets the scheduler run each thread independently with its own registers,
   stack, instruction pointer, and saved state.

`PID` answers “which process owns this memory?”, while `LWP` answers “which thread is running
on the CPU?”.

### 2. What would a thread *not* be able to do if it were a process instead? (Name two things threads share.)

A separate process is isolated and would lose direct access to:

1. **The same memory address space** (global variables and heap). Separate processes need
   explicit IPC (sockets, named pipes, shared memory) to exchange data.
2. **The same open resources and permissions**, such as file descriptors. Separate processes
   are isolated by the OS; writing to another process's memory is illegal and can trigger
   `SIGSEGV`.

### 3. In one sentence: why does `kill` on the PID stop all five threads at once?

`kill` sends a signal (default `SIGTERM`; `-9` = `SIGKILL`) to the process identified by that
PID, and because all five threads belong to that one process, they stop together.

## What breaks if I change this?

### 1. If `threads.py` used `os.fork()` four times instead of threads, how many rows would `ps -eLf` show, and where would `pstree` put the children?

**Answer:** 5 rows — the parent + four child processes. Each has a different PID, `NLWP = 1`,
and `PID = LWP`. `pstree` shows the children as normal branches **without** braces.

Tested with the fork fixture (`test_fork.py` / `start-fork.sh`):

```text
$ cat fork.pids
872707
872709
872710
872711
872712

$ ps -eLf | grep '[f]ork.py'
UID      PID    PPID   LWP  C NLWP ... CMD
gabrial  872707  1089  872707 0  1 ... python3 fork.py
gabrial  872709  872707 872709 0  1 ... python3 fork.py
gabrial  872710  872707 872710 0  1 ... python3 fork.py
gabrial  872711  872707 872711 0  1 ... python3 fork.py
gabrial  872712  872707 872712 0  1 ... python3 fork.py

$ pstree -p "$FP"
python3(872707)─┬─python3(872709)
                ├─python3(872710)
                ├─python3(872711)
                └─python3(872712)
```

- The four children share **PPID = parent PID** (`872707`).
- The parent has its own PPID (`1089`, the shell/session).
- `ps -Lf -p "$FP"` shows only the parent's one row because that process has one thread.

### 2. If one thread crashed with an unhandled exception, would the process exit?

**No.** An unhandled exception in a worker thread kills only that thread, prints its traceback
to stderr, and leaves the main thread and other threads running.

- `thread.join()` returns as soon as the crashed thread ends; it does not re-raise the
  exception.
- `daemon=True` makes no difference to worker crashes. It only controls what happens when the
  main thread exits: daemon threads are killed, non-daemon threads keep the process alive.

### 3. If you removed `time.sleep(300)` and the workers returned immediately, which commands would still show five rows, and why?

**None of them.** The workers finish immediately, `main()` returns, and the process exits in
milliseconds.

- Processes and threads exist only while running; the kernel removes them from the active
  process table.
- `ps` and `pstree` are momentary snapshots, not history.
- `time.sleep(300)` was intentional: it kept all five threads alive for 5 minutes so you could
  capture the PID and inspect them.

## Run log

### 1. Setup

`./setup.sh` created the fixture under `/tmp/linux-security-lab/01-02-process-vs-thread/`.

### 2–3. Start and remember the PID

```text
$ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 1597431

$ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.pid)

$ echo "$P"
1597431
```

> Observation: I tried Omarchy's `btop` but did not see the PIDs change or understand how
> that would affect them.

### 4. Threads share one PID

```text
$ ps -Lf -p "$P"
UID      PID    PPID   LWP  C NLWP STIME TTY   TIME     CMD
gabrial  1597431  1121  1597431 0 5 16:31 pts/23 00:00:00 python3 threads.py
gabrial  1597431  1121  1597433 0 5 16:31 pts/23 00:00:00 python3 threads.py
gabrial  1597431  1121  1597434 0 5 16:31 pts/23 00:00:00 python3 threads.py
gabrial  1597431  1121  1597435 0 5 16:31 pts/23 00:00:00 python3 threads.py
gabrial  1597431  1121  1597436 0 5 16:31 pts/23 00:00:00 python3 threads.py
```

### 5. Cheap summary line

```text
$ ps -o pid,ppid,nlwp,comm -p "$P"
PID      PPID NLWP COMMAND
1597431  1121    5 python3
```

### 6. Tree view

```text
$ pstree -p "$P"
python3(1597431)─┬─{python3}(1597433)
                 ├─{python3}(1597434)
                 ├─{python3}(1597435)
                 └─{python3}(1597436)
```

### 7. Kernel task list

`ls /proc/$P/task` returned five entries:

```text
1597431  1597433  1597434  1597435  1597436
```

### 8. Same thread group, different task IDs

```text
$ grep -H -E '^(Tgid|Pid):' /proc/$P/task/*/status
Tgid: 1597431   (same on all five)
Pid:  1597431, 1597433, 1597434, 1597435, 1597436
```

### 9. Threads share one address space

```text
$ sha256sum /proc/$P/task/*/maps
0c147dcbe5069e8f3204b5b1211de72edd940e949eb0596b71cf85c984a3ba78  /proc/1597431/task/1597431/maps
```

The same hash appeared for all five `/maps` paths (`1597431`, `1597433`–`1597436`).

### 10. Stop it

```text
$ kill "$P"
$ ps -p "$P"
PID TTY   TIME CMD
```

`kill` exited cleanly and the process disappeared.
