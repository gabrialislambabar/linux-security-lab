# Lab 05 — Remove privilege with systemd options

**Tier:** 3 · **Time:** 20 min · **Outcome:** replace root with systemd sandbox options and record what was removed.

## Predict

Write in `notes.md`:

1. What does `NoNewPrivileges=yes` block: setuid binaries, file capabilities, or
   both?
2. What does `PrivateTmp=yes` change that a normal `chmod` cannot?
3. If the user manager refuses a property, is the service more or less privileged
   than you intended?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/04-05-systemd-hardening` and an
`observe.md`. Exit `0`.

If it fails: `no systemd user manager` means you are in a context without a user
session (a bare TTY, some containers). Use the container for labs 02–04 and come
back to this lab in a desktop session.

### 2. Start a transient user unit

```bash
systemd-run --user --unit=lab-hardening --property=NoNewPrivileges=yes --property=PrivateTmp=yes sleep 120
```

Expected: `Running as unit: lab-hardening.service`. Exit `0`.

What can go wrong: `Failed to start transient service unit: Access denied` means the
user manager does not allow that property; remove it and record the refusal. Do not
add sudo.

### 3. Read the effective properties

```bash
systemctl --user show lab-hardening -p NoNewPrivileges -p PrivateTmp -p User -p ExecMainPID
```

Expected: `NoNewPrivileges=yes`, `PrivateTmp=yes`, `User=` (empty for a user unit,
because it already runs as you), and a numeric PID.

What can go wrong: a property that shows `no` after you requested `yes` was refused
or ignored. Record the actual value, not the requested one.

### 4. Compare with a normal process

```bash
cat /proc/self/status | grep -E 'NoNewPrivs|CapEff'
```

Expected: `NoNewPrivs: 0` for your shell. The hardened unit has `NoNewPrivs: 1`
(check `/proc/<ExecMainPID>/status`).

What can go wrong: reading the unit's `/proc` entry needs the PID from step 3. If the
unit already exited (`sleep 120` is short), start it again.

### 5. Stop it

```bash
systemctl --user stop lab-hardening
```

Expected: no output. `systemctl --user is-active lab-hardening` prints `inactive`.

What can go wrong: `Unit lab-hardening.service not loaded` means it already stopped;
that is fine.

## Observe

Fill `observe.md`. A user unit already runs as you, so `User=` is empty. The added
options remove abilities you did not ask for: `NoNewPrivileges` stops setuid/file-cap
escalation, and `PrivateTmp` gives the service its own `/tmp` view.

## Explain it back

1. Which of the two properties is a kernel flag and which is a mount namespace?
2. Why is `User=` empty for a user unit, and why is that still least privilege?
3. What would you add to make the unit unable to write most of the filesystem?

## What breaks if I change this?

Predict, then test:

- Add `--property=ProtectSystem=strict`. Does the user manager accept it? What breaks
  in a unit that needs to write a file?
- Remove `PrivateTmp=yes`. Can the service see your `/tmp` files again?
- Start the unit with `--property=User=root` as your user. What does systemd say, and
  why is that the correct refusal?

## Clean up

```bash
systemctl --user stop lab-hardening 2>/dev/null || true
systemctl --user reset-failed lab-hardening 2>/dev/null || true
./cleanup.sh
```

Expected: no `lab-hardening` unit remains, lab directory removed. No system unit was
touched.
