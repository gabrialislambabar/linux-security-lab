# Lab 01 — Variables, quoting, and loops

**Tier:** 1 · **Time:** 15–30 min · **Outcome:** I can use variables, substitution,
conditionals, and loops with quoted expansions.

## Predict

Write your answer before running anything: two files in `data/` are `alpha.txt` and
`beta.txt`, and a third is named `notes with space.txt`. If a `for` loop over
`data/*` prints `printf '%s\n' $f` (no quotes), how many lines does that third file
produce, and how many does `printf '%s\n' "$f"` produce? Also write down the exit code
you expect from `./greet.sh` when you give it no name.

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/09-01-variables-loops` followed by a
list of created paths and the commands to run next.

If it fails: `ERROR: run this as your normal user, not root` means your shell is root;
`ERROR: command not found: date` never happens on a normal system — read the first
`ERROR:` line, it names the cause.

### 2. Enter the lab directory

```bash
cd /tmp/linux-security-lab/09-01-variables-loops
```

Expected: no output. `pwd` now ends in `09-01-variables-loops`.

What can go wrong: `cd: no such file or directory` means setup did not run or was
cleaned up. Run `./setup.sh` again — it is idempotent and wipes the old copy.

### 3. Read the script before running it

```bash
sed -n '1,40p' greet.sh
```

Expected: 20 lines starting with `#!/usr/bin/env bash`. You can see `name="${1:-}"`,
`today="$(date +%F)"`, an `if [[ -z ... ]]`, and a `while` loop.

What can go wrong: nothing is spent by reading first. If the file looks empty, setup
did not complete.

### 4. One argument

```bash
./greet.sh Ada
```

Expected output (shape, not exact date):

```text
Hello, Ada. Today is 2025-01-31.
  line 1 of 1
```

What can go wrong: `Permission denied` means the execute bit is missing — the setup
sets mode 755, so that points at a copy you made yourself. `name: unbound variable`
means the `:-` default was removed from `${1:-}`.

### 5. Two arguments, one loop

```bash
./greet.sh Ada 3
```

Expected output: the same `Hello, Ada. Today is <date>.` line, then three lines
`  line 1 of 3`, `  line 2 of 3`, `  line 3 of 3` — four lines in total.

What can go wrong: a single `line 1 of 1` line means the second argument never reached
`repeat`; check that `${2:-1}` is still in the script.

### 6. Missing argument takes the usage branch

```bash
./greet.sh
```

Expected: on stderr, `usage: /tmp/linux-security-lab/09-01-variables-loops/greet.sh NAME [COUNT]`
and no greeting line.

What can go wrong: a greeting with an empty name means the `if [[ -z "$name" ]]` test was
lost. Note that `-z` on an unset variable needs the `:-` default, which is why `-u` is
switched on.

### 7. Prove the exit code

```bash
printf 'exit code was %s\n' "$?"
```

Expected: `exit code was 2`. This reads `$?` from the command you just ran in the same
shell.

What can go wrong: `exit code was 0` means you ran something else in between — `$?` only
remembers the very last command. `exit code was 1` means the script used `die`-style
`exit 1` instead of the usage code `2`.

### 8. The loop that respects spaces

```bash
./list-data.sh
```

Expected: exactly four lines, in this order:

```text
file 1: alpha.txt
file 2: beta.txt
file 3: notes with space.txt
total=3
```

What can go wrong: `file 3: notes` / `file 4: with` / `file 5: space.txt` means `$f`
lost its quotes. Five lines and `total=5` is the same bug.

### 9. The same loop without quotes

```bash
for f in data/*; do printf 'unquoted: %s\n' $f; done
```

Expected: five lines — `unquoted: data/alpha.txt`, `unquoted: data/beta.txt`, then
`unquoted: data/notes`, `unquoted: with`, `unquoted: space.txt`.

What can go wrong: if you see three `unquoted:` lines here, your shell did not split the
value and the comparison with the next step teaches nothing — check you typed `$f`, not
`"$f"`.

### 10. The same loop with quotes

```bash
for f in data/*; do printf 'quoted: %s\n' "$f"; done
```

Expected: three lines, the last one `quoted: data/notes with space.txt`.

What can go wrong: four lines here means the quotes were lost in copy-paste. This one
pair of commands, 9 and 10, is the whole quoting lesson.

### 11. Syntax check without running

```bash
bash -n greet.sh
```

Expected: no output at all, exit code `0`.

What can go wrong: `syntax error near unexpected token` or `unexpected end of file`
means the script is unreadable as written, usually a missing `fi` or `done`. Fix it
before running it; break-it case 04 is entirely about this.

### 12. ShellCheck, only if you have it

```bash
command -v shellcheck || printf 'shellcheck not installed — optional, skip this step\n'
```

Expected: either a path such as `/usr/bin/shellcheck`, or the word-for-word message
`shellcheck not installed — optional, skip this step`. Both are fine.

What can go wrong: nothing. This lab does not need ShellCheck; `pacman -S shellcheck` is
optional and no script here installs it.

## Observe

- The greeting line had three parts: a literal, a variable, and a command substitution.
  Only the last one can change between runs on the same machine.
- `$?` is `2` after a usage error, not `1`. That distinction is the subject of lab 02.
- `./list-data.sh` said `total=3` while the unquoted loop printed five names. The number
  of files never changed; only the number of *words* did. Word splitting is the bug name.
- `bash -n` says "I can read this" and says nothing about whether it does the right
  thing. That gap is what break-it cases 01, 02, and 03 live in.

Write in `notes.md` under **Command log**: the two loop commands and how many lines each
produced. Under **Explain it back**, answer why `"$f"` is not the same as `$f` when a
filename contains a space.

## Explain it back

1. Why does `printf '%s\n' $f` split `notes with space.txt` into three arguments, while
   `printf '%s\n' "$f"` passes one?
2. `today="$(date +%F)"` — what would `today=$(date +%F)` change, and what would
   `today='$(date +%F)'` change?
3. Why does `./greet.sh` return `2` and not `1`?

## What breaks if I change this?

If you remove the double quotes from `"$data_dir"/*` in `list-data.sh`, the script breaks
for any directory whose path contains a space. If you remove `:-` from `${1:-}` while
`set -u` is on, the script dies with `name: unbound variable` instead of printing usage —
a crash where a message belonged. If you replace `exit 2` with `exit 0`, a caller
script can no longer tell that it called `greet.sh` wrongly, and lab 02's assertions
become impossible. Predict each of those three, then test one of them on a copy.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/09-01-variables-loops`.
