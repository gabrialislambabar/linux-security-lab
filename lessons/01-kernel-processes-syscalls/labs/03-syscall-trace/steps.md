# Lab 03 — Trace a Command into the Kernel

**Tier:** 1 · **Time:** 20–30 min · **Outcome:** you can trace a command to `execve`/`clone`
with `strace` and map a child PID to its parent.

## Predict

Write your answers in `notes.md` first:

1. You type `strace ... bash -c 'ls'`. How many `execve` calls will appear: one, two, or
   three? Which program is loaded by each?
2. Where does `clone` fit in? Does `ls` need it, or does `bash`?
3. The traced shell exits with status `0`. Which syscall collected that status?
4. What changes if you drop `-f` from the command?

## Run

Run from this lab's directory
(`lessons/01-kernel-processes-syscalls/labs/03-syscall-trace/`).

### 1. Setup

```bash
./setup.sh
```

Expected with `strace` installed: `Lab directory: /tmp/linux-security-lab/01-03-syscall-trace`,
a line `strace found at: /usr/bin/strace`, `Created .../commands.txt`, then four commands to
run. Exit status `0`.

Expected **without** `strace` (this is the supported outcome, not a bug): on stderr the three
lines

```text
strace is not installed, and this lab cannot run without it.

Install it yourself, then run ./setup.sh again:

  sudo pacman -S strace
```

and exit status **3**. Install it with that exact command in your own terminal, then re-run
`./setup.sh`. Nothing is installed for you and nothing else is created.

If it fails: `ERROR: run this as your normal user, not root` — you are root; leave the root
shell. Any other error means `bin/lib.sh` is not where it should be; run from the lab
directory.

### 2. Confirm the tool

```bash
command -v strace
```

Expected: one path, `/usr/bin/strace`, exit status `0`.

What can go wrong: no output and exit status `1` means it is not installed — go back to step 1
and read the pacman line.

### 3. The trace

```bash
strace -f -e trace=execve,clone,wait4 bash -c 'ls'
```

Expected: first the `ls` output (your own files, on stdout), then on stderr a short trace
ending with `+++ exited with 0 +++`. The lines you must find are these (PIDs and hex values
differ every run):

```text
execve("/usr/bin/bash", ["bash", "-c", "ls"], 0x7ffd... /* NN vars */) = 0
clone(child_stack=NULL, flags=CLONE_CHILD_CLEARTID|CLONE_CHILD_SETTID|SIGCHLD, child_tidptr=0x...) = 12345
[pid 12345] execve("/usr/bin/ls", ["ls"], 0x...) = 0
[pid 12345] +++ exited with 0 +++
wait4(-1, [{WIFEXITED(s) && WEXITSTATUS(s) == 0}], 0, NULL) = 12345
+++ exited with 0 +++
```

Read it as a story: `bash` is loaded (`execve`), `bash` copies itself (`clone`, returning the
child's PID), the child is loaded with `ls` (`[pid 12345] execve`), and the parent collects
the child's status (`wait4` returning the same `12345`).

What can go wrong: no `clone` line at all — your `bash` optimised away the fork because `ls`
was the only command. That is not an error: run step 6, which forces a child. `clone3(` instead
of `clone(` is the same syscall on newer kernels; note which one you got. `strace: command not
found` — step 2 failed.

### 4. Count the `execve` calls

```bash
strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('
```

Expected: `2`. One `execve` for `/usr/bin/bash`, one for `/usr/bin/ls`.

What can go wrong: `1` means bash replaced itself instead of forking (see step 6). `3` or more
means `ls` is a shell function or an alias that runs something else — check `type ls`.

### 5. The two lines that matter

```bash
strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'
```

Expected: two lines — a `clone(...) = <N>` and a `wait4(...) = <N>` with **the same `<N>`**.
That number is the child PID, and it matches the `[pid <N>]` prefix on the `execve("/usr/bin/ls"`
line from step 3.

What can go wrong: only `clone` appears, no `wait4` — the shell may be using `waitid`; the
parent→child mapping is still provable from the `[pid N]` prefixes. If the numbers differ, you
piped two separate trace runs together; run the command once and read it in one screen.

### 6. Force a real child

```bash
strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'
```

Expected: at least three `execve` lines (bash, `ls`, `cat`), at least two `clone` lines, and
several `[pid ...]` prefixes. A pipeline always needs child processes, so `clone` cannot
disappear here.

What can go wrong: `strace: attaching to pid ...` style noise is harmless. Permission errors
would mean `ptrace` is restricted (`kernel.yama.ptrace_scope`) — that affects attaching to
other users' processes, not your own children.

### 7. Save the evidence

```bash
strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2> /tmp/linux-security-lab/01-03-syscall-trace/trace.log
```

Expected: `ls` output on your terminal, and the full trace written to
`/tmp/linux-security-lab/01-03-syscall-trace/trace.log`, exit status `0`. That file is the
evidence you quote in lab 04.

What can go wrong: `No such file or directory` means setup never ran (the directory is
missing) — run step 1.

## Observe

Copy three numbers into `notes.md`:

- the `clone` return value (= child PID),
- the `wait4` return value (must be the same number),
- the count from step 4 (`2`).

Then find, in `trace.log`, the `[pid <child>]` prefix on the `execve` of `/usr/bin/ls` and
check that it equals the `clone` return value. That single check is the whole lab: it proves
which process image was replaced.

## Explain it back

1. In your own words: what did `clone` create, and what did `execve` replace?
2. Why is `execve` a security-relevant syscall? (Hint: what happens to the credentials and
   the executable's expected binary when a path is swapped?)
3. Why can you not follow the child without `-f`?

## What breaks if I change this?

- Drop `-f` and run the same command. Which lines disappear, and why does the parent→child
  mapping become impossible? Predict first, then look.
- Add `exec` before `ls` (`bash -c 'exec ls'`) and predict the `execve` count: `1` or `2`?
  Reason about what `exec` does to the shell before running it.
- Run the same trace on a command that does not exist (`bash -c 'nosuchcmd'`). Which syscall
  reports the failure, and what does it return? That is what a program sees as
  "command not found".

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/01-03-syscall-trace`. Paste the three numbers and
the three key lines from `trace.log` into `notes.md` before you clean up — they are needed in
lab 04.
