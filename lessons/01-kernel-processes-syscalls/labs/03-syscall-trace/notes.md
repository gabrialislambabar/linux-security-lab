# Lab 03 — Syscall trace notes

## Predict

### 1. You type `strace ... bash -c 'ls'`. How many `execve` calls will appear: one, two, or three? Which program is loaded by each?

I don't know about this myself. I think I will know it by practicing.

### 2. Where does `clone` fit in? Does `ls` need it, or does `bash`?

I don't know about `clone` either.

### 3. The traced shell exits with status `0`. Which syscall collected that status?

I don't know what syscall does nor what it means, so I think after studying it I will
understand it.

### 4. What changes if you drop `-f` from the command?

I don't know what `-f` does. I know `-p` makes output pretty-print but `-f` I don't know.
I have a gut thought that it is relevant to output. I think this maybe due to C++.

---

## Run log

### 1. Setup

First attempt — `strace` was not installed, so setup stopped with exit code 3:

```text
.../labs/03-syscall-trace main ❯ ./setup.sh
strace is not installed, and this lab cannot run without it.

Install it yourself, then run ./setup.sh again:

  sudo pacman -S strace
```

After installing `strace`, setup succeeded:

```text
.../labs/03-syscall-trace main ❯ ./setup.sh
Lab directory: /tmp/linux-security-lab/01-03-syscall-trace
strace found at: /usr/bin/strace
Created /tmp/linux-security-lab/01-03-syscall-trace/commands.txt

Run these one at a time (the first one is the important one):
  strace -f -e trace=execve,clone,wait4 bash -c 'ls'
  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('
  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'
  strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'
```

### 2. Confirm the tool

`command -v strace` confirmed the binary is at `/usr/bin/strace` (the setup line above also
printed `strace found at: /usr/bin/strace`).

### 3. The trace

```text
.../labs/03-syscall-trace main ❯ strace -f -e trace=execve,clone,wait4 bash -c 'ls'
execve("/usr/bin/bash", ["bash", "-c", "ls"], 0x7ffeb95a9938 /* 218 vars */) = 0
execve("/usr/bin/ls", ["ls"], 0x5622a4126c00 /* 218 vars */) = 0
CHECK.md  cleanup.sh  notes.md	setup.sh  steps.md
+++ exited with 0 +++
```

> Observation: there is no `clone` line here. For a single command, bash can replace itself
> with `ls` instead of cloning (this is why step 6 forces a real child with a pipeline).

### 4. Count the `execve` calls

```text
.../labs/03-syscall-trace main ❯ strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('
2
```

> Result: `2` (`bash` and `ls`).

### 5. The two lines that matter

```text
.../labs/03-syscall-trace main ❯ strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'
```

> No output — expected for the single-command case that optimised the fork away; step 6
> provides the `clone`/`wait4` lines.

### 6. Force a real child

I used `timeout` and `echo` to capture the output:

```text
.../labs/03-syscall-trace main ❯ timeout 5s strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'
echo "exit=$?"
execve("/usr/bin/bash", ["bash", "-c", "ls | cat"], 0x7fff5e187e08 /* 218 vars */) = 0
clone(child_stack=NULL, flags=CLONE_CHILD_CLEARTID|CLONE_CHILD_SETTID|SIGCHLDstrace: Process 249013 attached
, child_tidptr=0x7fc9aa312e50) = 249013
[pid 249008] clone(child_stack=NULL, flags=CLONE_CHILD_CLEARTID|CLONE_CHILD_SETTID|SIGCHLDstrace: Process 249014 attached
, child_tidptr=0x7fc9aa312e50) = 249014
[pid 249008] wait4(-1 <unfinished ...>
[pid 249013] execve("/usr/bin/ls", ["ls"], 0x5642cf527c00 /* 218 vars */ <unfinished ...>
[pid 249014] execve("/usr/bin/cat", ["cat"], 0x5642cf527c00 /* 218 vars */ <unfinished ...>
[pid 249013] <... execve resumed>)      = 0
[pid 249014] <... execve resumed>)      = 0
CHECK.md
cleanup.sh
notes.md
setup.sh
steps.md
[pid 249014] +++ exited with 0 +++
[pid 249013] +++ exited with 0 +++
<... wait4 resumed>, [{WIFEXITED(s) && WEXITSTATUS(s) == 0}], 0, NULL) = 249014
wait4(-1, [{WIFEXITED(s) && WEXITSTATUS(s) == 0}], 0, NULL) = 249013
--- SIGCHLD {si_signo=SIGCHLD, si_code=CLD_EXITED, si_pid=249014, si_uid=1000, si_status=0, si_utime=0, si_stime=0} ---
wait4(-1, 0x7ffe7a119214, WNOHANG, NULL) = -1 ECHILD (No child processes)
+++ exited with 0 +++
exit=0
```

> Note: this output appeared after using `timeout 5s` and `echo`.
> Key numbers: `clone` returned `249013` and `249014`; `[pid 249013]` ran `execve("/usr/bin/ls")`,
> `[pid 249014]` ran `execve("/usr/bin/cat")`; `wait4` collected `249014` then `249013`;
> final exit status `0`.

### 7. Save the evidence

Not recorded in these notes — re-run and record it so it can be quoted in lab 04:

```bash
strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2> /tmp/linux-security-lab/01-03-syscall-trace/trace.log
```

> Tip: for the pipeline case that actually produces `clone`/`wait4` lines, save that trace
> instead (or capture both): `strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat' 2> .../trace.log`.
