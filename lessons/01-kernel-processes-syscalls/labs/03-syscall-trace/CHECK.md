# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `./setup.sh` with `strace` present | exit `0`; `Lab directory: /tmp/linux-security-lab/01-03-syscall-trace`; line starts `strace found at: /` | Re-run from the lab directory; `ERROR:` lines say what is missing |
| 2 | `./setup.sh` without `strace` | exit **3**, and the last stderr line is exactly `  sudo pacman -S strace`; **no** directory is created | If it exited 0 without strace, the guard in `setup.sh` was bypassed — do not continue |
| 3 | `command -v strace` | `/usr/bin/strace`, exit `0` | Empty output + exit `1` = not installed |
| 4 | Step 3 trace, `execve` of bash | one line beginning `execve("/usr/bin/bash", ["bash", "-c", "ls"]` and ending `= 0` | `execve("/usr/bin/ls"` as the **first** line means your shell skipped bash — check the command you typed |
| 5 | Step 3 trace, `clone` | a line matching `clone(.*) = [0-9]+` **or** `clone3(` returning `= [0-9]+`; the number is ≥ `2` | No clone line at all: your `bash` optimised the fork away — rows 6–7 accept that only if the `ls \| cat` run shows at least 2 clones |
| 6 | Parent → child mapping | a line `[pid <N>] execve("/usr/bin/ls"` where `<N>` is the **same number** `clone` returned | Different numbers = you mixed two trace runs; re-run once and read one screen |
| 7 | `wait4` | a `wait4(` line whose return value equals the `clone` return value `<N>` | No `wait4` at all: the shell used `waitid` — quote the `[pid N] ... +++ exited` line instead and say so in `notes.md` |
| 8 | Exit status of the trace | last line `+++ exited with 0 +++`; `echo $?` after the trace prints `0` | `+++ exited with 2 +++` means `ls` failed (run it in a readable directory) |
| 9 | Step 4 count | `2` (bash + ls); with `ls | cat` at least `3` | `1` = bash exec'd itself into `ls`; note it and use step 6 |
| 10 | `trace.log` written | `test -s /tmp/linux-security-lab/01-03-syscall-trace/trace.log` exits `0`; it contains at least one `execve(` and one `clone` line | Empty file = stderr was not redirected (missing `2>`) |
| 11 | `notes.md` recorded | three numbers: clone return value, `wait4` return value (equal), and the `execve` count | Prose without the numbers is not a pass |
| 12 | Cleanup | `Removed /tmp/linux-security-lab/01-03-syscall-trace`; the path no longer exists | Leftover directory means cleanup did not run |

## Explain-it-back rubric

- Award yourself a pass only if you mention: `clone` **creates** the child process (returning
  its PID), `execve` **replaces** the program image in that child while the PID stays the
  same, `wait4` **collects** the child's exit status, and `-f` is what makes `strace` follow
  the child into a separate `[pid ...]` stream.
- Also required: your own three numbers, with the clone and `wait4` values equal, plus one
  sentence on why `execve` matters for security (it decides *which* file becomes the running
  program, so path and permission mistakes there are exploitable).

## If you skipped this lab

Skipping is recorded, not failed: note in `notes.md` that `strace` was missing, that you ran
the printed pacman command (or chose not to), and continue with lab 04 using the trace
excerpt from `steps.md` as your example evidence. Do not tick the PROGRESS.md box for this
outcome until you have run the trace yourself.
