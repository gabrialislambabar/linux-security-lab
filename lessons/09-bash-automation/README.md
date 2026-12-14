# Lesson 09 — Bash automation

## Goal

Write short Bash programs that a security reviewer would trust: variables that stay
quoted, loops that do not split filenames, exit codes you can assert, and reports you
can rebuild from a pipeline. You finish by delivering `system-health.sh`, a
six-section health report that keeps working when one of its tools is missing.

## Words you need first

- **Bash** — the shell that runs your commands and reads shell scripts, one line at a
  time, from top to bottom.
- **Shebang** — the first line of a script, `#!/usr/bin/env bash`, that tells the
  kernel which program should interpret the file.
- **Variable** — a name that holds a value: `user="alice"`. Reading it back is called
  **expansion**: `"$user"` becomes `alice`.
- **Quoting** — wrapping an expansion in double quotes so its value stays one word.
  `$f` can split into several words and glob wildcards; `"$f"` cannot.
- **Command substitution** — `$(...)`. The shell runs the command inside, and its
  output becomes the text of the expression: `today="$(date +%F)"`.
- **Exit code** — the number a command leaves behind. `0` means success; anything
  else means some kind of failure. `$?` is the code of the command you just ran.
- **`set -euo pipefail`** — three safety switches. `-e`: stop when a command fails.
  `-u`: stop when you read an unset variable. `-o pipefail`: a pipeline fails if any
  stage fails, not just the last one.
- **Pipeline** — `a | b`. The output of `a` becomes the input of `b`.
- **Redirection** — where output goes. `>` replaces a file, `>>` appends to it,
  `2>` sends only the error stream.
- **`tee`** — writes its input to a file *and* to the screen at the same time, so a
  pipeline can be recorded.
- **`trap`** — code that runs when the script exits, even on failure. Used to remove
  temporary files.
- **Parse error** — a script the shell cannot even read: unbalanced quotes, a missing
  `fi`, `done`, or `esac`. `bash -n` finds these without running anything.
- **PATH** — the ordered list of directories the shell searches for a command. A
  directory placed first in `PATH` shadows the real command, which is how a lab can
  fake a broken tool without touching the system.
- **Idempotent** — running it twice leaves the same result as running it once. Every
  `setup.sh` here is idempotent.
- **ShellCheck** — a static checker for shell scripts. Optional in this lesson; the
  labs work without it.

## What you will be able to do

- I can use variables, substitution, conditionals, and loops with quoted expansions.
  — `labs/01-variables-loops`
- I can handle exit codes and failures. — `labs/02-exit-codes`
- I can combine redirection and pipes into a report. — `labs/03-pipes-redirection`
- I can deliver `system-health.sh` with all six sections and one failure path.
  — `labs/04-health-report`

## Order of work

1. [labs/01-variables-loops](labs/01-variables-loops/steps.md) — variables, `$(...)`,
   `if`, `for`, and why quoting decides whether a filename survives.
2. [labs/02-exit-codes](labs/02-exit-codes/steps.md) — `set -euo pipefail`, `exit 2`
   for bad usage, `exit 1` for a failed job, and a cleanup `trap`.
3. [labs/03-pipes-redirection](labs/03-pipes-redirection/steps.md) — build a
   timestamped report with pipelines, `tee`, and `>>`, then verify its format.
4. [labs/04-health-report](labs/04-health-report/steps.md) — assemble
   `system-health.sh` with the six required sections and a tested missing-tool path.
5. [break-it](break-it/01-unquoted-vars/README.md) — four broken scripts to diagnose
   in order:
   [01-unquoted-vars](break-it/01-unquoted-vars/README.md),
   [02-set-e-masked](break-it/02-set-e-masked/README.md),
   [03-world-writable-script](break-it/03-world-writable-script/README.md),
   [04-parse-error](break-it/04-parse-error/README.md).

## Safety tier

This lesson uses **Tier 1 only**: every file you create lives under
`/tmp/linux-security-lab/09-*`, you own all of it, and nothing else on the machine is
touched.

- No `sudo`, no container, no systemd unit, no network.
- No script reads or writes outside `/tmp/linux-security-lab`.
- The lab 04 "missing tool" case is simulated inside the lab directory with a flag and
  a `PATH` shim, so no real command is removed or damaged.
- Tier 4 (VM) is not needed here. The optional notes for changing LSM/IMA
  *enforcement* live in [`vm/README.md`](../../vm/README.md) and are documentation
  only.

## Before you start

```bash
cd ~/Projects/kernel-practice/linux-security-lab
```

```bash
./bin/preflight.sh
```

Expected: a `Tier 1 always available` line at the end and no `[missing]` entry for
`bash`, `uname`, `ps`, `df`, or `date`. If `system-health.sh` cannot find one of those
in lab 04, you will see the missing-tool path instead — that is the point of the lab,
but a genuinely missing `ps` should be installed before you start.

ShellCheck is optional in this lesson. If you want it:

```bash
sudo pacman -S shellcheck
```

No lab script installs anything, and no lab script fails when `shellcheck` is absent.

## When you are done

Tick the four Lesson 09 boxes in [`PROGRESS.md`](../../PROGRESS.md). The completion
test at the bottom of that file includes "Produce a working `system-health.sh` report
with one handled failure", which is exactly what lab 04's `CHECK.md` measures.
