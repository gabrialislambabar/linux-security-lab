# Lab 07-01 — Unit anatomy

**Tier:** 3 · **Time:** 15–30 min · **Outcome:** I can read unit state, `ExecStart`,
user, and dependencies.

Run every command below from this directory
(`lessons/07-services-troubleshooting/labs/01-unit-anatomy`).

## Predict

Write your answer before running anything:

1. `systemd-run --user --unit=lab-anatomy sleep 120` creates a unit. Where is its
   unit file on disk?
2. `systemctl --user show -p User lab-anatomy` — will it print your username, an
   empty line, or `root`?
3. `systemctl --user list-dependencies lab-anatomy` — will `sysinit.target` appear
   in that tree?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/07-01-unit-anatomy` and a line
saying `lab-anatomy.service (cleared)`.
If it fails: `no systemd user manager for this session` means you are in a shell
without a user manager (bare TTY, `ssh -T`, a cron job). Log in normally and retry.

### 2. Start a transient unit

```bash
systemd-run --user --unit=lab-anatomy sleep 120
```

Expected: exactly one line, `Running as unit: lab-anatomy.service` (recent versions
add a second line about the transient timer; either way the unit name is printed).
What can go wrong: `Failed to start transient service unit: Unit lab-anatomy.service
already exists.` — an old run is still loaded. Run `./cleanup.sh`, then `./setup.sh`,
then this command again.

### 3. Is it active?

```bash
systemctl --user is-active lab-anatomy
```

Expected: `active`.
What can go wrong: `inactive` or `failed` means the 120 s already elapsed (or the
`sleep` was started without its argument). Restart from section 2.

### 4. The four fields

```bash
systemctl --user show -p ExecStart -p User -p Requires -p After lab-anatomy
```

Expected, four lines in this order:

```text
ExecStart={ path=/usr/bin/sleep ; argv[]=/usr/bin/sleep 120 ; ... }
User=
Requires=
After=...
```

`ExecStart` must contain both `path=/usr/bin/sleep` **and** `120`; `User=` must be
**empty**; `Requires=`/`After=` print something (a transient unit lists a few
slices/targets — the exact list varies by systemd version, write down what you get).
What can go wrong: `Unit lab-anatomy.service could not be found.` — the `sleep` in
section 2 finished, so the unit was collected. Start it again.

### 5. Prove there is no file

```bash
systemctl --user show -p Transient -p UnitFileState lab-anatomy
```

Expected: `Transient=yes` and `UnitFileState=` (empty). That is the definition of a
transient unit: it exists only inside the running manager.
What can go wrong: `Transient=no` means you are looking at an installed unit from a
different lab — check the unit name.

### 6. Dependencies

```bash
systemctl --user list-dependencies lab-anatomy
```

Expected: first line `lab-anatomy.service`, then a tree of `● ├─` entries naming
`app.slice` and/or `basic.target` and their own dependencies.
What can go wrong: an empty output means the unit is gone (see section 4). If you
see `sysinit.target`, you are running `systemctl` without `--user` and are reading
the **system** manager — stop and add `--user`.

### 7. Where does it actually run?

```bash
systemctl --user show -p MainPID -p ControlGroup lab-anatomy
```

Expected: `MainPID=` a non-zero number, and
`ControlGroup=/user.slice/user-<uid>.slice/user@<uid>.service/app.slice/lab-anatomy.service`.
What can go wrong: `MainPID=0` means the process already exited; the `ControlGroup`
line is then empty too.

### 8. Follow the PID to a real process

```bash
ps -o pid,user,args -p "$(systemctl --user show -p MainPID --value lab-anatomy)"
```

Expected: one row, user = your username, args = `sleep 120`.
What can go wrong: `error: process ID list syntax error` or `no such process`
means `MainPID` was `0`; the unit expired between commands.

## Observe

Open `notes.md` and record, in the command log:

- the exact `ExecStart` line, and the fact that `120` appears twice (once as the
  path argument list, once inside `argv[]`);
- that `User=` is empty, and your answer to why;
- the `ControlGroup` path — note that it is under `user@<uid>.service`, not under
  a system `system.slice`;
- that `Transient=yes` with an empty `UnitFileState` means nothing can be edited: to
  change this unit you must stop it and start a new one.

## Explain it back

1. Why is `User=` empty, and what would happen if a user unit did try to set
   `User=someoneelse`?
2. `Requires=` versus `After=`: which one can fail a start, and which one only
   orders?
3. Why does `systemctl --user status` show a cgroup path containing your UID?

## What breaks if I change this?

Before trying it, predict: what does
`systemd-run --user --unit=lab-anatomy sleep` (no number) produce? Which field of
`status` changes, and what exit status appears in the journal?

Then `systemctl --user stop lab-anatomy` and try it. Record what you predicted and
what actually happened. (`sleep` with no operand exits `1` and prints its own usage
message to the journal.)

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/07-01-unit-anatomy`. The unit is stopped
and reset first, so `systemctl --user is-active lab-anatomy` afterwards prints
`inactive` (or `unknown`).
