# Lab 02 — Process vs thread notes

## Predict

### 1. A Python program starts four worker threads. How many rows will `ps -eLf` show for it — one, four, or five?

If a Python program starts four worker threads, it should make a process ID for four
different things. But if the threads originate from 1 program then maybe 1 row will be shown.
I would say that if each single process within a process — if it is shown as PID — then it
will show 4 of those threads and the program itself as well, making a total of 5.

### 2. How many PIDs will `ls /proc/<pid>/task` list?

It may list all the PIDs of the things that are running in `/proc`. Or maybe it may display
PIDs of tasks. Since we have written `proc/<pid>/task` and nothing is written extra, I can't
ignore the word `task`. I presume that it is to narrow down the PIDs that we want.

### 3. If two threads write into the same variable, do they see each other's writes? Do two separate processes?

They will do their own separate processes and I don't think they can see each other's writes.
Now I don't understand the word itself — of "see each other's writes". But to look at each
other's data, that would not be true because the PID command doesn't do that. And yes, they
will most likely have 2 separate processes because that is how processes are assigned a PID.
Each process has a different PID, but here we are not talking about separate PID but separate
process. They should do separate processes. But since a single variable is used, the two
processes belong to that same variable.

### 4. What will `pstree -p <pid>` draw for a multi-threaded process: extra child processes, or something in braces?

A tree should draw out all the PIDs. `-p` is going to make it look pretty. And all the PIDs
will be written in rows. And for a multi-threaded process, the children are going to be
mentioned in the rows too.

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
.../labs/02-process-vs-thread main ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 242205

.../labs/02-process-vs-thread main ❯ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.pid)

.../labs/02-process-vs-thread main ❯ echo "$P"
242205
```

> Observation: I tried Omarchy's `btop` but couldn't see a change like the PIDs having
> changed, and I didn't know how that would affect PIDs. Even when I tried to verify, I
> didn't see any changes.

### 4. Threads share one PID

```text
.../labs/02-process-vs-thread main ❯ ps -Lf -p "$P"
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD
gabrial   154725    1116  154725  0    5 20:42 pts/4    00:00:00 python3 threads.py
gabrial   154725    1116  154736  0    5 20:42 pts/4    00:00:00 python3 threads.py
gabrial   154725    1116  154737  0    5 20:42 pts/4    00:00:00 python3 threads.py
gabrial   154725    1116  154738  0    5 20:42 pts/4    00:00:00 python3 threads.py
gabrial   154725    1116  154739  0    5 20:42 pts/4    00:00:00 python3 threads.py
```

> Note: this captured output shows PID `154725` from an earlier copy — not `$P` `242205`.
> See the step 6 run below (`179098`) for output that matches the recorded `$P`.

### 5. The cheap summary line

```text
.../labs/02-process-vs-thread main ❯ ps -o pid,ppid,nlwp,comm -p "$P"
    PID    PPID NLWP COMMAND
 154725    1116    5 python3
```

### 6. The tree view

First attempt — `pstree -p "$P"` produced no tree:

```text
.../labs/02-process-vs-thread main ❯ pstree -p "$P"

.../labs/02-process-vs-thread main ❯ echo "P=<$P>"
P=<154725>
```

> This was unexpected: even though I ran `setup.sh` and started the program, `pstree` showed
> nothing. Then I ran steps 2 and 3 again to start the thread process and get its PID, then
> ran `pstree` again and the whole tree appeared:

```text
.../labs/02-process-vs-thread main ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 179098

.../labs/02-process-vs-thread main ❯ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.pid)

.../labs/02-process-vs-thread main ❯ pstree -p "$P"
python3(179098)─┬─{python3}(179100)
                ├─{python3}(179101)
                ├─{python3}(179102)
                └─{python3}(179103)
```

### 7. The kernel's own list of tasks

```text
.../labs/02-process-vs-thread main ❯ ls /proc/$P/task
Permissions Size User    Date Modified Name
dr-xr-xr-x     - gabrial 16 Dec 21:14  179098
dr-xr-xr-x     - gabrial 16 Dec 21:14  179100
dr-xr-xr-x     - gabrial 16 Dec 21:14  179101
dr-xr-xr-x     - gabrial 16 Dec 21:14  179102
dr-xr-xr-x     - gabrial 16 Dec 21:14  179103
```

### 8. Same thread group, different task ids

```text
.../labs/02-process-vs-thread main ❯ grep -H -E '^(Tgid|Pid):' /proc/$P/task/*/status
/proc/179098/task/179098/status:Tgid:	179098
/proc/179098/task/179098/status:Pid:	179098
/proc/179098/task/179100/status:Tgid:	179098
/proc/179098/task/179100/status:Pid:	179100
/proc/179098/task/179101/status:Tgid:	179098
/proc/179098/task/179101/status:Pid:	179101
/proc/179098/task/179102/status:Tgid:	179098
/proc/179098/task/179102/status:Pid:	179102
/proc/179098/task/179103/status:Tgid:	179098
/proc/179098/task/179103/status:Pid:	179103
```

### 9. Threads share one address space

```text
.../labs/02-process-vs-thread main ❯ sha256sum /proc/$P/task/*/maps
c3d2f9b5450628452e4209a3654fe4b4fdd95ebd87b6e4cb706a8e6e80d212a4  /proc/179098/task/179098/maps
c3d2f9b5450628452e4209a3654fe4b4fdd95ebd87b6e4cb706a8e6e80d212a4  /proc/179098/task/179100/maps
c3d2f9b5450628452e4209a3654fe4b4fdd95ebd87b6e4cb706a8e6e80d212a4  /proc/179098/task/179101/maps
c3d2f9b5450628452e4209a3654fe4b4fdd95ebd87b6e4cb706a8e6e80d212a4  /proc/179098/task/179102/maps
c3d2f9b5450628452e4209a3654fe4b4fdd95ebd87b6e4cb706a8e6e80d212a4  /proc/179098/task/179103/maps
```

### 10. Stop it

```text
.../labs/02-process-vs-thread main ❯ kill "$P"

.../labs/02-process-vs-thread main ❯ ps -p "$P"
    PID TTY          TIME CMD
```
