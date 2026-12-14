# Lab 04 — Diagnose and repair a broken user service

**Tier:** 3 · **Time:** 30 min · **Outcome:** diagnose and repair a broken user service without sudo.

## Predict

Write in `notes.md`: a service fails immediately. Which three pieces of evidence do
you check first, and in what order?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/07-04-break-fix` and a
`lab-broken.service` in `~/.config/systemd/user/`. Exit `0`.

If it fails: `no systemd user manager` means this is not a user session; use a
desktop terminal.

### 2. Try to start it

```bash
systemctl --user start lab-broken
```

Expected: `systemctl start` may return `0` even though the service fails a moment
later. The job was queued; the exec failure happens in the child. Do **not** trust the
start exit code as the diagnosis.

What can go wrong: if the unit stays active and serves traffic, it is not the broken
unit; run `systemctl --user cat lab-broken` and check the path.

### 3. Give it a moment

```bash
sleep 1
```

Expected: no output. The failed exec is recorded now.

### 4. Status

```bash
systemctl --user status lab-broken --no-pager
```

Expected: `Active: failed` and `status=203/EXEC`, which means the executable could not
be executed.

What can go wrong: `203/EXEC` is the important clue. A different code (`1`, `2`,
`217/USER`) points somewhere else.

### 5. Journal

```bash
journalctl --user -u lab-broken -b --no-pager | tail -5
```

Expected: a line containing `Failed to execute ... servr.sh: No such file or
directory`.

What can go wrong: no journal lines means the unit never ran; check `status` again.

### 6. Read the unit

```bash
systemctl --user cat lab-broken
```

Expected: `ExecStart=/tmp/linux-security-lab/07-04-break-fix/servr.sh`.

### 7. Fix the path

```bash
sed -i 's|/servr\.sh|/server.sh|' "$HOME/.config/systemd/user/lab-broken.service"
```

Expected: no output. The unit now points at the existing `server.sh`.

What can go wrong: `sed` on the wrong path edits nothing; verify with
`systemctl --user cat lab-broken` after the reload.

### 8. Reload and restart

```bash
systemctl --user daemon-reload
```

Expected: no output. systemd reads the changed unit.

```bash
systemctl --user restart lab-broken
```

Expected: no output, exit `0`.

### 9. Verify, do not assume

```bash
systemctl --user is-active lab-broken
```

Expected: `active`.

```bash
ss -tlnp | grep 8095
```

Expected: a LISTEN line on `127.0.0.1:8095` owned by python3.

What can go wrong: `active` but no listener means the process is running and serving
another port; read the journal.

## Observe

The evidence chain is: status → exit code → journal line → unit file → fix →
daemon-reload → restart → active → listener. Each step narrows the cause. `203/EXEC`
is not "permission denied on the port"; it is "the program could not be started".

## Explain it back

1. What does `203/EXEC` mean, and which files should you check?
2. Why is `daemon-reload` needed after editing a unit file?
3. Why is `is-active` alone not proof the service works?

## What breaks if I change this?

Predict, then test only this lab unit:

- Remove the execute bit from `server.sh`. What exit code do you get now?
- Change the port to one that is already in use. What does the journal say?
- Point `ExecStart` at `/usr/bin/false`. What is `status=` now?

## Clean up

```bash
systemctl --user stop lab-broken 2>/dev/null || true
./cleanup.sh
```

Expected: unit stopped, file removed, daemon reloaded, lab directory gone.
