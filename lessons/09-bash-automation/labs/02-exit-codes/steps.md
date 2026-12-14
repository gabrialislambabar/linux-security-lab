# Lab 02 — Exit codes and failures

**Tier:** 1 · **Time:** 15–30 min · **Outcome:** I can handle exit codes and failures.

## Predict

Write your answer before running anything: `copy-pair.sh` takes `SRC DST`. Predict the
exit code for (a) no arguments, (b) a source file that does not exist, (c) a successful
copy. Then predict what is left in `src/` after case (b) — is the half-made temporary
file still there, and which line removed it?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/09-02-exit-codes`, then the created
paths, then `expected exit codes are 2, 1, and 0 in that order.`

If it fails: an `ERROR:` line names the cause. `ERROR: missing 'mktemp'` would mean a
broken coreutils install; nothing here is installed by the lab.

### 2. Enter the lab directory

```bash
cd /tmp/linux-security-lab/09-02-exit-codes
```

Expected: no output.

What can go wrong: `cd: no such file or directory` — run `./setup.sh` again.

### 3. Read the script before trusting it

```bash
sed -n '1,40p' copy-pair.sh
```

Expected: 24 lines. Look for `set -euo pipefail`, `exit 2` inside `usage()`, the
`trap ... EXIT` line, `exit 1` for the missing file, and `trap - EXIT` before the
success message.

What can go wrong: an empty file means setup did not run.

### 4. All three exit codes at once

```bash
./assert-exit-codes.sh
```

Expected: exactly these three lines, in this order:

```text
missing-arg exit=2
missing-source exit=1
success exit=0
```

What can go wrong: `missing-arg exit=1` means `usage()` uses `exit 1`; `missing-source
exit=0` means the missing-file check is gone or the command's status is being swallowed;
`exit=127` means the path to `copy-pair.sh` is wrong.

### 5. Reproduce the usage case by hand

```bash
./copy-pair.sh
```

Expected: on stderr, `usage: /tmp/linux-security-lab/09-02-exit-codes/copy-pair.sh SRC DST`,
and no file created.

What can go wrong: a `copied ... to` line means `$# -ne 2` is not being tested.

### 6. Read the code it left behind

```bash
printf 'exit code was %s\n' "$?"
```

Expected: `exit code was 2`.

What can go wrong: anything other than `2` means you ran another command in between;
`$?` is overwritten by every command.

### 7. Make it fail with a real error

```bash
./copy-pair.sh src/nope.txt src/out.txt
```

Expected: two stderr lines — `ERROR: no such file: /tmp/linux-security-lab/09-02-exit-codes/src/nope.txt`
and then `trap: removed temp file`.

What can go wrong: no `trap:` line means the `trap ... EXIT` was removed; the temporary
file is then left in `src/`, which step 12 will show you.

### 8. The failure code

```bash
printf 'exit code was %s\n' "$?"
```

Expected: `exit code was 1` — a real failure, distinct from the usage code `2`.

What can go wrong: `2` means the script took the usage branch, i.e. it saw the wrong
number of arguments; `0` means `set -e` was removed and the failure was ignored.

### 9. The success case

```bash
./copy-pair.sh src/input.txt src/out.txt
```

Expected: exactly one line, `copied /tmp/linux-security-lab/09-02-exit-codes/src/input.txt to /tmp/linux-security-lab/09-02-exit-codes/src/out.txt`,
and *no* `trap:` line, because `trap - EXIT` cancels the trap after the copy succeeds.

What can go wrong: a `trap:` line on success means `trap - EXIT` is missing, so the
trap would try to delete a file that was already moved.

### 10. The success code

```bash
printf 'exit code was %s\n' "$?"
```

Expected: `exit code was 0`.

What can go wrong: `1` means the copy itself failed — check step 9's message.

### 11. Prove the copy is byte-identical

```bash
sha256sum src/input.txt src/out.txt
```

Expected: two lines with the **same** 64-hex-digit hash, the first ending
`src/input.txt`, the second ending `src/out.txt`.

What can go wrong: different hashes mean the copy was truncated; equal hashes with one
`No such file` line means `out.txt` was never created.

### 12. No leftovers

```bash
ls -1 src/
```

Expected: exactly `input.txt` and `out.txt` — two lines, no `.tmp` file.

What can go wrong: a third name like `out.txt.a1B2c3.tmp` is the leaked temporary file;
that is what the `trap` exists to prevent.

### 13. Syntax check

```bash
bash -n copy-pair.sh
```

Expected: no output, exit code `0`.

What can go wrong: an `unexpected end of file` line means the `trap` line was edited and
left with an unbalanced quote.

## Observe

Three different failures got three different codes: `2` for "you called me wrong", `1`
for "I ran and something failed", `0` for success. `assert-exit-codes.sh` proves all
three in one run — that is how a lab, a CI job, or a `CHECK.md` can test a script without
reading its output. And note the trap's line appears in the failing run but not the
successful one: `trap - EXIT` is the difference.

A trap also fires on a signal, not only on `exit`. Nothing here is left behind because
of it.

Write in `notes.md` under **Command log**: the three exit codes and the one command that
produced each. Under **What breaks if I change this?**, write what would happen if the
`trap` were removed.

## Explain it back

1. Why is `2` a better code than `1` for a usage error, and who benefits from the
   difference?
2. What exactly does `trap - EXIT` cancel, and what would leak without it?
3. `assert-exit-codes.sh` writes `"$@" >/dev/null 2>&1 || code=$?`. Why not
   `if ! "$@"; then code=$?; fi`?

## What breaks if I change this?

`if ! cmd; then code=$?; fi` always stores `0`, because `!` inverts the status and the
shell test sees success — the failing code is lost. Removing `set -e` lets the script
walk past the failed `cp` and report success with a truncated file. Removing `-u` lets
an empty `src` become the literal string and `cp` then copies garbage. Removing
`pipefail` would matter only once you add a pipeline here, which is exactly what lab 03
does.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/09-02-exit-codes`.
