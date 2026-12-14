# Lab 07-02 — Logs as evidence

**Tier:** 3 · **Time:** 15–30 min · **Outcome:** I can use journal evidence to find
the failure cause and exit code.

Run every command below from this directory
(`lessons/07-services-troubleshooting/labs/02-logs-as-evidence`).

## Predict

Write your answer before running anything:

1. `systemd-run --user --unit=lab-fail /bin/sh -c 'echo lab-marker; exit 7'` — will
   `systemd-run` itself exit `0` or `7`?
2. Where does the string `lab-marker` end up: the terminal, the journal, both, or
   neither?
3. After the unit fails, does `systemctl --user is-active lab-fail` print `failed`,
   `inactive`, or `active`?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/07-02-logs-as-evidence` and a line
saying `lab-fail.service (cleared)`.
If it fails: `no systemd user manager` — you are outside a desktop/user session.

### 2. Start a unit that is guaranteed to fail

```bash
systemd-run --user --unit=lab-fail /bin/sh -c 'echo lab-marker; exit 7'
```

Expected: `Running as unit: lab-fail.service`, and the shell prompt returns with
success **even though the service failed** — `systemd-run` only reports that the job
was queued. That gap is the whole point of this lab.
What can go wrong: `Unit lab-fail.service already exists.` means an earlier run is
still loaded; `./cleanup.sh` then repeat from section 1.

### 3. The unit's state

```bash
systemctl --user is-active lab-fail
```

Expected: `failed` (briefly `activating`, then `failed`).
What can go wrong: `inactive` means the unit was already reset by `cleanup.sh`; start
again from section 2.

### 4. The human view

```bash
systemctl --user status lab-fail --no-pager
```

Expected: a `Loaded:` line, `Active: failed (Result: exit-code)`, and a `Process:`
line ending in `status=7`.
What can go wrong: `Unit lab-fail.service could not be found.` — reset or never
started; section 2 fixes it.

### 5. The journal for one unit

```bash
journalctl --user -u lab-fail -b --no-pager
```

Expected: 4–6 lines, including a `Started`/`Starting` line, your `lab-marker` line,
`lab-fail.service: Main process exited, code=exited, status=7` and
`lab-fail.service: Failed with result 'exit-code'.`
What can go wrong: `No journal files were found.` means the user journal is not
persistent or not being written; check `journalctl --user -n 1` — if that also
fails, this lab cannot be done on this system (report it, do not "fix" it with sudo).

### 6. The same entries with no decoration

```bash
journalctl --user -u lab-fail -b --no-pager -o cat
```

Expected: just the messages, one line each; `lab-marker` appears alone on its line,
which proves service **stdout** is captured in the journal too.
What can go wrong: empty output with a non-zero exit is "no entries match"; confirm
section 5 showed entries.

### 7. The machine-readable verdict

```bash
systemctl --user show -p ExecMainStatus -p ExecMainCode -p Result -p NRestarts lab-fail
```

Expected:

```text
ExecMainStatus=7
ExecMainCode=1
Result=exit-code
NRestarts=0
```

`ExecMainCode=1` means "the process exited normally, by itself" (no signal), and
`7` is the number `sh` was told to return.
What can go wrong: `ExecMainStatus=0` with `Result=success` means your `exit 7` was
lost — usually shell quoting: the `-c` argument must be one quoted string.

### 8. Filter by severity instead of by unit

```bash
journalctl --user -b --no-pager -p err -n 15
```

Expected: up to 15 entries at error severity or worse from **all** user units,
including the `lab-fail` failure lines.
What can go wrong: no output at all is normal on a quiet session. That is the lesson:
`-u` is precise, `-p err` is a wide net — use `-u` first when you know the unit.

### 9. Clear the failure without losing the evidence

```bash
systemctl --user reset-failed lab-fail
```

Expected: no output, exit status `0`.
What can go wrong: `Failed to reset failed state of unit lab-fail.service: Unit
lab-fail.service not loaded.` — nothing to reset, which is also fine.

### 10. Proof the evidence outlives the unit

```bash
journalctl --user -u lab-fail -b --no-pager -o cat | grep -c lab-marker
```

Expected: `1` (or more if you ran section 2 several times). The unit is now
`inactive` and its state is gone, yet the journal still answers.
What can go wrong: `0` — the journal rotated or you filtered with a different boot
(`-b`). Record the number you got and why.

## Observe

In `notes.md`, paste the exact `Main process exited` line and the exact `Result=`
value. Then write one sentence that separates the three things people confuse:
the **command's** exit status in your shell (`systemd-run` → 0), the **unit's**
result (`Result=exit-code`), and the **process's** exit status (`ExecMainStatus=7`).

## Explain it back

1. Why can `systemd-run` succeed while the service fails?
2. Which of `ExecMainStatus`, `ExecMainCode`, and `Result` would tell you the process
   was killed by a signal instead of exiting — and to what values would they change?
3. What does `-b` do, and what evidence would you lose without it?

## What breaks if I change this?

Before trying it: change the command to
`systemd-run --user --unit=lab-fail2 /bin/sh -c 'kill -TERM $$'`. Predict
`ExecMainCode` and `ExecMainStatus` for a signal death, then run it, run
`systemctl --user show -p ExecMainCode -p ExecMainStatus lab-fail2`, and compare.
Clean up with `systemctl --user reset-failed lab-fail2`.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/07-02-logs-as-evidence`. The unit is
stopped and reset; the journal keeps the history, which is intended.
