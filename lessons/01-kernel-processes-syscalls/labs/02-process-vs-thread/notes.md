# Lab 02 — Process vs thread notes

## Predict

### 1. A Python program starts four worker threads. How many rows will `ps -eLf` show for it — one, four, or five?

#### Searching for information to answer this question

`ps` stands for process status. It displays information about currently running processes.

And:

- `-e`: display all process
- `-L`: display threads (LWP -- lightweight process)
- `-f`: full-format listing (more detailed information)

We use `ps` command when we want to know what is happening inside our linux system.
For example:

- Which processes are currently running?
- Which user owns a particular process?
- What is the PID (Process ID) of a program?
- Which process is consuming resources or behaving unexpectedly?
- How many threads does a process have?
- What command started a particular process?

To show the answer, i ran the process again and i want to share this that

```text
…/labs/02-process-vs-thread main  ? ❯ ps -eLf | grep '[p]ython3 threads.py' | wc -l
5
```

This above is m approach, and the bottom is the approach that i was asked to give or make
with my commands in the lab, this is the step 4.

```text
…/labs/02-process-vs-thread main  ? ❯ ps -Lf -p "$P"
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD
gabrial  1893530    1121 1893530  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893532  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893533  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893534  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893535  0    5 18:38 pts/23   00:00:00 python3 threads.py
```

Both show that my approach to use grep to list the number of process is 5 and the lab step 4
command also shows 5 processes, they all have same pid, And the NLWP shows that the number
of them is 5.

#### Study of commands

##### Understanding the command

```bash
ps -eLf | grep '[p]ython3 threads.py' | wc -l
```

1. `ps -eLf` — Process information
   - `ps`: Displays information about running processes.
   - `-e`: Displays all processes.
   - `-L`: Displays individual threads (Lightweight Processes).
   - `-f`: Displays information in full-format listing.

   Together, this gives us a detailed listing of all processes and their threads.

2. `|` — Pipe operator

   Connects the commands together.

   - Takes the standard output (stdout) of the command on the left.
   - Sends it to the standard input (stdin) of the command on the right.
   - Allows multiple commands to form a processing pipeline.

3. `grep '[p]ython3 threads.py'` — Filtering

   `grep` searches the incoming text for lines matching the specified pattern.

   - `python3`: Identifies the Python interpreter.
   - `threads.py`: Identifies the Python script being executed.
   - Together, they help identify the process associated with that particular script.

   Why write `[p]ython3` instead of `python3`?

   This is a useful shell trick.

   If you write:

   ```bash
   grep 'python3 threads.py'
   ```

   The `grep` command itself contains the text `python3 threads.py` in its command-line
   arguments. Consequently, it can match its own process entry.

   By writing:

   ```bash
   grep '[p]ython3 threads.py'
   ```

   We use a regular expression character class. It matches the literal text `python3
   threads.py`, but the pattern itself is written differently in the `grep` command's
   arguments. This prevents `grep` from matching its own command line.

4. `| wc -l` — Counting
   - `wc`: Word Count utility.
   - `-l`: Counts newline characters (effectively the number of lines in this output).

   It receives the filtered output from `grep` and counts the matching lines.

---

Second command

```bash
ps -Lf -p "$P"
```

| Part | Meaning |
|---|---|
| `ps` | Displays process information. |
| `-L` | Displays individual threads belonging to the selected process. |
| `-f` | Displays full-format information. |
| `-p` | Selects a process using its PID (Process ID). |
| `"$P"` | Expands the shell variable `P` and passes its value as the PID. |

How do they work together?

Suppose:

```bash
P=1234
ps -Lf -p "$P"
```

1. Bash expands `$P` into `1234`.
2. `ps` receives the PID selection `-p 1234`.
3. `ps` retrieves information about that particular process.
4. `-L` makes it display the individual threads belonging to that process.
5. `-f` provides additional process information.

### 2. How many PIDs will `ls /proc/<pid>/task` list?

#### Searching for information to answer the question

Understanding ls /proc/<pid>/task
ls /proc/<pid>/task

Component	Meaning
ls	Lists the contents of a directory.
/proc	Virtual filesystem containing information about running processes and kernel/system information.
<pid>	Placeholder for a numerical Process ID.
/task	Directory containing information about the threads belonging to that process.
Important: <pid> is not something you type literally. You replace it with an actual PID.

For example:
ls /proc/1234/task

 - ls /proc/<pid>/task lists 5 entries: 1 main thread + 4 worker threads.
  - The main thread's TID equals the process PID. There are no child processes in this list.

  Fix these statements:

  1. “The main thread was TID, and the other 4 were child threads” → say: the main thread has a TID equal to the process PID; the other four TIDs belong
  to the four worker threads of the same process. “Child threads” is confusing — they are just worker threads, not child processes.
  2. “We see that the TID have the same hash number as PID” → this is inaccurate. In ps -Lf -p "$P":
    - the PID column is the same on all five rows,
    - the LWP column is different on every row,
    - only one LWP equals the PID (the main thread).
    - There is no “hash” here; the hash appeared earlier in sha256sum /proc/$P/task/*/maps, not in the task list.
  3. “A process can have a child process running in it with its own pid” → misleading. A parent process can spawn a separate child process; the child is
  not “inside” the parent. It has its own PID, its own address space, and its PPID points to the parent. It appears at /proc/<childpid>, not inside
  /proc/<parentpid>/task. Threads, unlike child processes, live inside the parent’s address space and share its PID.

  A clean wording is:

  │ ls /proc/<pid>/task lists 5 entries for the Python program: the main thread’s TID, which equals the process PID, and four worker-thread TIDs. In ps
  -Lf -p "$P", all five rows share the same PID, while the five LWP values are different; the LWP equal to the PID is the main thread.

### 3. If two threads write into the same variable, do they see each other's writes? Do two separate processes?

Two threads in a shared process can see eachothers writes to shared variables by default. Two proceses cannot see eachother's writes by default unless they explicitly set up a shared memory bridge.


#### 1. Why Threads See Each Other's Writes

In Linux, every running program (a process) is given an "illusion" called a **virtual address space**—making the program believe it has its own large, private block of memory. Inside the Linux kernel, this entire address space (code, global variables, and heap) is tied together by a master blueprint called **`mm_struct`** (note: often confused with *mmap_struct*).

When a process spawns multiple threads, Linux lets all of those threads share that exact same `mm_struct`. Because they look at the same blueprint, inspecting `/proc/PID/task/TID/maps` shows identical memory mappings and read/write permissions for every thread in the group. If Thread A updates a global variable, Thread B immediately sees the change.

> **The Catch (Stacks & Race Conditions):** While threads share global and heap memory, each thread gets its own private **stack** for local function variables. Additionally, if two threads write to the same variable at the exact same time without protection—a technique called **locking** or **mutual exclusion** (like a mutex)—they can overwrite each other's work and corrupt the data.
> 
> 

#### 2. Why Separate Processes Are Isolated

Every separate process (with its own PID) is given its own completely isolated `mm_struct` and virtual address space. Even if Process A and Process B both try to read memory address `0x1000`, they are looking at completely different locations in physical RAM.

This isolation is enforced automatically by a piece of CPU hardware called the **MMU (Memory Management Unit)**. On every memory access, the MMU translates a program's fake *virtual address* into a real *physical address* using page tables. It also checks read/write/execute permission bits in hardware, ensuring Process A can never accidentally or maliciously touch Process B's memory.

#### 3. How Processes Intentionally Share Memory

Because the MMU isolates processes by default, two separate processes must explicitly ask the operating system to poke a hole between them using Inter-Process Communication (IPC). The fastest way to do this is via **Shared Memory**, which uses two standard functions:

* **`shm_open()`**: Creates or opens a named shared-memory object in the OS that both processes can reference (like a virtual file in RAM).
* **`mmap()`**: Maps that shared object (or a physical memory region) directly into each process's own virtual address space. Once mapped, the MMU translates *different* virtual addresses in Process A and Process B to the *exact same* physical page of RAM.



---

##### Quick Glossary for Beginners

* **MMU (Memory Management Unit):** The hardware chip inside your CPU that translates fake virtual addresses into real physical RAM locations and enforces security permissions.


* **`mm_struct`:** The Linux kernel data structure that acts as a process's "memory blueprint," tying together all of its virtual memory areas. Threads share it; separate processes each have their own.


* **`mmap()`:** A system call that maps a file, device, or shared memory region directly into a process's virtual address space.


* **`shm_open()`:** A function used alongside `mmap()` to create a named chunk of shared RAM so two unrelated processes can find and share the same data.
* **Locking / Mutual Exclusion:** A rule (like a lock or semaphore) ensuring only one thread or process can modify a shared variable at a time so data doesn't get corrupted.


---
---


### 4. What will `pstree -p <pid>` draw for a multi-threaded process: extra child processes, or something in braces?


**The short answer:** It draws **names inside `{curly braces}`**—not extra child processes.

```text
…/labs/02-process-vs-thread main ? ❯ pstree -p "$P"
python3(1597431)─┬─{python3}(1597433)
                 ├─{python3}(1597434)
                 ├─{python3}(1597435)
                 └─{python3}(1597436)

```

#### What `pstree` Is and Why We Use It

While commands like `ps` give you a detailed table of process attributes (such as `UID`, `PPID`, and `CMD`), **`pstree` displays running processes as a tree**. At a single glance, it helps you spot:

* **Parent–child relationships:** Which process launched (forked) another process.


* **Adopted processes (daemons/orphans):** When a parent stops or hands off a child, `pstree` makes it immediately obvious that `init` (PID 1) has taken over as its parent.


* **Threads vs. processes:** It visually groups worker threads underneath their owning process inside `{curly braces}` so you can immediately tell what is a separate program instance and what is just a thread inside one program.

#### Reading the Output: Child Processes vs. Threads

Even though the ID numbers look identical in length (`1597431` vs. `1597433`), `pstree` uses **`{curly braces}`** to draw an important distinction between two very different concepts in Linux:

* **Child Processes (no braces):** Created when an existing process clones itself using **`fork()`**. A child process is a separate, independent program instance with its own **Process ID (PID)** and its own isolated memory space. If `python3` had launched separate child processes, `pstree` would draw them as normal branches **without** curly braces.


* **Threads (`{curly braces}`):** Lightweight workers that run *inside* a single existing process. Instead of creating separate programs with isolated memory, threads share the exact same memory address space (so they can directly read and write the same variables). Because `pstree` wraps each worker in **`{python3}`** with its own Thread ID (TID), it is telling you that `1597433`–`1597436` are **threads** living inside the single `python3` process (`1597431`), not extra child processes.



#### Quick Takeaway

Because the output shows `{python3}(1597433)` through `{python3}(1597436)` in **curly braces**, `pstree -p` is confirming that `python3(1597431)` is a **multi-threaded process** with four worker threads sharing its memory.


---
---
---

## Explain it back

### 1. `ps -eLf` prints five rows for one program. Which column is the process and which is the thread? Why does the kernel need both numbers?

```text
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD
gabrial  1893530    1121 1893530  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893532  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893533  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893534  0    5 18:38 pts/23   00:00:00 python3 threads.py
gabrial  1893530    1121 1893535  0    5 18:38 pts/23   00:00:00 python3 threads.py

```

 Which Column Is the Process vs. the Thread?

* **`PID` (Process ID) = the Process:** Every row shows the exact same `PID` (`1893530`). In Linux, a `PID` uniquely identifies the running program instance as a whole. Because all five rows belong to the same `python3 threads.py` program, they share one `PID`.


* **`LWP` (Light-Weight Process) = the Thread:** Each row has a unique `LWP` number, which is Linux's label for a thread's **Thread ID (TID)**. Notice that `NLWP` (*Number of Light-Weight Processes*) is `5`—telling you there are five total threads inside this single process:
* **Row 1 (`LWP` = `1893530`):** Because the `LWP` matches the `PID`, this is the **main thread** that originally launched the program.
* **Rows 2–5 (`LWP` = `1893532`–`1893535`):** Because these `LWP` numbers are different from the `PID`, they are the **worker threads** spawned inside that process.



 Why Does the Kernel Need Both Numbers?

The Linux kernel has to manage two different jobs at once—**sharing resources** and **scheduling CPU time**—so it uses each ID for a separate purpose:

1. **`PID` (for Memory & Resource Sharing):** When a program starts, the kernel sets aside memory for the program's code and operating data. By grouping all five threads under one `PID`, the kernel knows they belong to the same process and share the same virtual address space (global variables, heap, and read/write permissions) as well as the same owner/permissions (`gabrial`).


2. **`LWP` / `TID` (for Independent Scheduling):** Modern kernels run tasks by slicing CPU time into tiny intervals (multi-tasking). Even though threads share memory, each thread must run independently—with its own CPU registers, instruction pointer, and execution state saved on every context switch. The kernel uses the unique `LWP` number to track and schedule each individual thread onto a CPU core without mixing up where each one left off.



 Quick Takeaway

* **`PID`** tells the kernel: *"Which **group** (process) owns this memory and these permissions?"*
* **`LWP`** tells the kernel: *"Which **individual worker** (thread) am I currently running on the CPU?"*

---
---
---



### 2. What would a thread *not* be able to do if it were a process instead? (Name two things threads share.)

If a thread were a separate process, the operating system would **isolate** it from the others. That means it would lose direct, automatic access to two core things that threads share:

1. **The same memory address space (global variables and heap):** Separate processes each get their own private memory, so one process cannot directly read or write another process's variables. To exchange data, they have to use explicit **Inter-Process Communication (IPC)** tools—such as **sockets** (a communication pipe between processes), **named pipes**, or **shared memory**.


2. **The same write permissions and open resources (like file descriptors):** Threads share the same process resources and permissions automatically, whereas separate processes are isolated by the OS. For example, if a separate process tries to write into another process's memory where it isn't allowed, the system blocks it and can even send a **segmentation violation (`SIGSEGV`)** signal for making illegal use of memory.

---

### 3. In one sentence: why does `kill` on the PID stop all five threads at once?

Because `kill` sends a termination signal (by default `SIGTERM`, or `SIGKILL` with `-9` for a kernel-forced stop) to the **entire process identified by that PID**, terminating the whole process and—since all five threads live inside and share that single process—stopping every thread in it at once.

## What breaks if I change this?

### - If `threads.py` used `os.fork()` four times instead of threads, how many rows would`ps -eLf` show, and where would `pstree` put the children? Predict, then try it in`/tmp` — nothing in the lab directory is needed.


I tried it and i can see that the ps -elf shows 5 rows. The ppid is the same. And each rows pid is the same as lwp
Otherwise in multi thread process, the PID is same for all threads but here in child processes, the pid is different for each thread.

And the pstree will show them as non curly braces.
The complete practice is here 

```
cd /tmp/linux-security-lab/01-02-process-vs-thread
    ./start-fork.sh
started parent pid 866821
all pids (parent first, then 4 children):
866821
866823
866824
866825
866826

…/linux-security-lab/01-02-process-vs-thread ❯ ps -Lf -p "$P"
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD

…/linux-security-lab/01-02-process-vs-thread ✗ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread                                                    
    ./start-fork.sh)
cat: /tmp/linux-security-lab/01-02-process-vs-thread: Is a directory

…/linux-security-lab/01-02-process-vs-thread ❯ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread)
cat: /tmp/linux-security-lab/01-02-process-vs-thread: Is a directory

…/linux-security-lab/01-02-process-vs-thread ✗ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.pid)

…/linux-security-lab/01-02-process-vs-thread ❯ ps -Lf -p "$P"
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD

…/linux-security-lab/01-02-process-vs-thread ✗ cat fork.pids                                                                                              
872707
872709
872710
872711
872712

…/linux-security-lab/01-02-process-vs-thread ❯ ps -eLf | grep '[f]ork.py'                                                                                 
gabrial   866821    1089  866821  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866823  866821  866823  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866824  866821  866824  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866825  866821  866825  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866826  866821  866826  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   872707    1089  872707  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872709  872707  872709  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872710  872707  872710  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872711  872707  872711  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872712  872707  872712  0    1 17:42 pts/26   00:00:00 python3 fork.py

…/linux-security-lab/01-02-process-vs-thread ❯ ps -Lf -p "$FP"
error: list of process IDs must follow -p

Usage:
 ps [options]

 Try 'ps --help <simple|list|output|threads|misc|all>'
  or 'ps --help <s|l|o|t|m|a>'
 for additional help text.

For more details see ps(1).

…/linux-security-lab/01-02-process-vs-thread ✗ pstree -p  "$FP"                                                                                           
No such user name:

…/linux-security-lab/01-02-process-vs-thread ✗ FP=$(cat fork.pid)

…/linux-security-lab/01-02-process-vs-thread ❯ pstree -p  "$FP"                                                                                           
python3(872707)─┬─python3(872709)
                ├─python3(872710)
                ├─python3(872711)
                └─python3(872712)

…/linux-security-lab/01-02-process-vs-thread ❯ ps -Lf -p "$FP"                                                                                            
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD
gabrial   872707    1089  872707  0    1 17:42 pts/26   00:00:00 python3 fork.py

…/linux-security-lab/01-02-process-vs-thread ❯ ps -eLf | grep '[f]ork.py'                                                                                 
gabrial   866821    1089  866821  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866823  866821  866823  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866824  866821  866824  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866825  866821  866825  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   866826  866821  866826  0    1 17:41 pts/26   00:00:00 python3 fork.py
gabrial   872707    1089  872707  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872709  872707  872709  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872710  872707  872710  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872711  872707  872711  0    1 17:42 pts/26   00:00:00 python3 fork.py
gabrial   872712  872707  872712  0    1 17:42 pts/26   00:00:00 python3 fork.py

…/linux-security-lab/01-02-process-vs-thread ❯
```



### - If one thread crashed with an unhandled exception, would the process exit? Look at `Thread.join()` and the daemon flag in the Python docs before answering.

 **No — the process does not exit.** In Python, an unhandled exception inside a worker thread only kills that one thread, prints its traceback to `stderr`, and leaves the main thread and all other threads running.

* **`thread.join()`:** Returns immediately as soon as the crashed thread terminates (it does not wait for a timeout or re-raise the exception).
* **`daemon=True`:** Makes no difference for worker crashes. It only controls what happens when the *main* thread finishes or crashes—killing any still-running daemon threads abruptly, while non-daemon threads keep the process alive.
### - If you removed the `time.sleep(300)` and the workers returned immediately, which of the commands above would still show five rows, and why?
**The short answer:** **None of them.** Once `time.sleep(300)` is removed, the script finishes and exits almost instantly—long before you can inspect it—so commands like `ps -eLf` and `pstree -p` will show zero rows (not five).

#### Why Nothing Shows Up

1. **Processes and threads only exist while running:** When a program finishes the task it was started for, it terminates immediately. The Linux kernel then reclaims the memory assigned to that process, stops scheduling it on the CPU, and removes it from the list of active processes.


2. **`ps` and `pstree` are real-time snapshots, not history logs:** Commands like `ps` only capture a **momentary snapshot** of the active processes running on the system at the exact instant you run the command. They do not remember programs that have already finished.


3. **Why `time.sleep(300)` was there in the first place:** A sleep call simply pauses execution for a set number of seconds. In the lab, `time.sleep(300)` was intentionally used to keep the main process and its four worker threads alive for 5 minutes—giving you enough time to capture the `PID` in `$P` and run `ps -eLf` and `pstree -p` while all five threads are still active.



#### What Happens Without the Sleep

Without `time.sleep(300)`, the Python script spawns the threads, the threads return immediately, and the entire process exits in a few milliseconds. By the time you run `ps -eLf` or `pstree -p "$P"`, that `PID` no longer exists in the kernel's active process table (or in `/proc`), so none of the commands will show the five rows.

---

## Run log

### 1. Setup

`./setup.sh` was run earlier to create the fixture under
`/tmp/linux-security-lab/01-02-process-vs-thread/`.

### 2. Start the bash thread process

```text
~ ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 226359

~ ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 226442
```

> Note: running `start.sh` a second time starts a second copy of the process.

### 3. Remember the PID in a shell variable

I ran `start.sh` again and stored the PID:

```text
…/labs/02-process-vs-thread main ? ❯  bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 1597431
```

> Observation: I tried Omarchy's `btop` but couldn't see a change like the PIDs having
> changed, and I didn't know how that would affect PIDs. Even when I tried to verify, I
> didn't see any changes.

### 4. Threads share one PID

```text
ps -Lf -p "$P"
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD
gabrial  1597431    1121 1597431  0    5 16:31 pts/23   00:00:00 python3 threads.py
gabrial  1597431    1121 1597433  0    5 16:31 pts/23   00:00:00 python3 threads.py
gabrial  1597431    1121 1597434  0    5 16:31 pts/23   00:00:00 python3 threads.py
gabrial  1597431    1121 1597435  0    5 16:31 pts/23   00:00:00 python3 threads.py
gabrial  1597431    1121 1597436  0    5 16:31 pts/23   00:00:00 python3 threads.py
```

> Note: this captured output shows PID `154725` from an earlier copy — not `$P` `242205`.
> See the step 6 run below (`179098`) for output that matches the recorded `$P`.

### 5. The cheap summary line

```text
…/labs/02-process-vs-thread main ? ❯ ps -o pid,ppid,nlwp,comm -p "$P"
    PID    PPID NLWP COMMAND
1597431    1121    5 python3
```

### 6. The tree view

First attempt — `pstree -p "$P"` produced no tree:

```text
…/labs/02-process-vs-thread main ? ❯ pstree -p "$P"
python3(1597431)─┬─{python3}(1597433)
                 ├─{python3}(1597434)
                 ├─{python3}(1597435)
                 └─{python3}(1597436)
```

### 7. The kernel's own list of tasks

```text
…/labs/02-process-vs-thread main ? ❯ ls /proc/$P/task
Permissions Size User    Date Modified Name
dr-xr-xr-x     - gabrial 24 Dec 16:32   1597431
dr-xr-xr-x     - gabrial 24 Dec 16:32   1597433
dr-xr-xr-x     - gabrial 24 Dec 16:32   1597434
dr-xr-xr-x     - gabrial 24 Dec 16:32   1597435
dr-xr-xr-x     - gabrial 24 Dec 16:32   1597436
```

### 8. Same thread group, different task ids

```text
…/labs/02-process-vs-thread main ? ❯ grep -H -E '^(Tgid|Pid):' /proc/$P/task/*/status
/proc/1597431/task/1597431/status:Tgid:	1597431
/proc/1597431/task/1597431/status:Pid:	1597431
/proc/1597431/task/1597433/status:Tgid:	1597431
/proc/1597431/task/1597433/status:Pid:	1597433
/proc/1597431/task/1597434/status:Tgid:	1597431
/proc/1597431/task/1597434/status:Pid:	1597434
/proc/1597431/task/1597435/status:Tgid:	1597431
/proc/1597431/task/1597435/status:Pid:	1597435
/proc/1597431/task/1597436/status:Tgid:	1597431
/proc/1597431/task/1597436/status:Pid:	1597436
```

### 9. Threads share one address space

```text
…/labs/02-process-vs-thread main ? ❯ sha256sum /proc/$P/task/*/maps
0c147dcbe5069e8f3204b5b1211de72edd940e949eb0596b71cf85c984a3ba78  /proc/1597431/task/1597431/maps
0c147dcbe5069e8f3204b5b1211de72edd940e949eb0596b71cf85c984a3ba78  /proc/1597431/task/1597433/maps
0c147dcbe5069e8f3204b5b1211de72edd940e949eb0596b71cf85c984a3ba78  /proc/1597431/task/1597434/maps
0c147dcbe5069e8f3204b5b1211de72edd940e949eb0596b71cf85c984a3ba78  /proc/1597431/task/1597435/maps
0c147dcbe5069e8f3204b5b1211de72edd940e949eb0596b71cf85c984a3ba78  /proc/1597431/task/1597436/maps
```

### 10. Stop it

```text
…/labs/02-process-vs-thread main ? ❯ kill "$P"

…/labs/02-process-vs-thread main ? ❯ ps -p "$P"
    PID TTY          TIME CMD
```
You said: “each thread will perform its own task or subtask but they should have the same process.” That is correct.

  - Each thread has its own: TID/LWP, stack, program counter, registers, scheduling state — so it can execute its own part of the work
  independently.
  - Threads share: the process PID/Tgid, address space (code, heap, global variables), open files, and most process resources.
  - That is why all five /proc/.../maps files have the same content.

  Now Q3: two threads writing the same variable

  Because threads share one address space:

  - Two threads in the same process see each other's writes to the same shared variable. If thread A executes counter = 5, thread B can
  observe counter == 5 — there is no copy between them.
  - This is why concurrency bugs exist: if both write without a lock, one may overwrite the other, and updates may interleave. Seeing each
   other's writes is what makes synchronization necessary.

  Two separate processes:

  - Each has its own address space, so a normal variable in process A is not visible in process B. Process B has its own copy.
  - They can only share data through explicit mechanisms: shared memory (mmap with MAP_SHARED, SysV shm), files, pipes, sockets, or other
  IPC.
  - fork() creates a separate process with a copy-on-write address space: after fork, changes in the child do not appear in the parent's
  variables.

  So the short logically derived answer is:

  │ Two threads in one process do see each other's writes because they share one address space; two separate processes do not (unless they
   explicitly use shared memory/IPC).

  This connects directly to your evidence: five identical /maps hashes = one shared address space = threads; different /maps = separate
  address spaces = processes.
