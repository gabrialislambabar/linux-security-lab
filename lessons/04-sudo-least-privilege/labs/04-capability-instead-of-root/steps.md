# Lab 04 — One capability instead of root

**Tier:** 2 · **Time:** 25 min · **Outcome:** replace root with a capability and record exactly what privilege it grants.

## Predict

Write in `notes.md`:

1. Which single capability allows binding port 80?
2. Why is that safer than running the whole Python interpreter as root?
3. What does the `=ep` in `cap_net_bind_service=ep` mean?

## Run

```bash
./bin/sandbox.sh lab lessons/04-sudo-least-privilege/labs/04-capability-instead-of-root
```

Expected: `Lab directory: /tmp/linux-security-lab/04-04-capability`, a copy of
`python3-cap`, and a root shell.

### 1. Confirm no capability

```bash
getcap /tmp/linux-security-lab/04-04-capability/python3-cap
```

Expected: no output. The binary has no file capabilities.

What can go wrong: `getcap: command not found` means libcap is missing from the
image; rebuild with `./bin/sandbox.sh build`.

### 2. Without the capability

```bash
runuser -u alice -- /tmp/linux-security-lab/04-04-capability/python3-cap /tmp/linux-security-lab/04-04-capability/bind80.py
```

Expected: a traceback ending in `PermissionError: [Errno 13] Permission denied`.
Exit status `1`.

What can go wrong: `Address already in use` means port 80 is occupied; change the
port in `bind80.py` and repeat.

### 3. Add exactly one capability

```bash
setcap cap_net_bind_service=ep /tmp/linux-security-lab/04-04-capability/python3-cap
```

Expected: no output. Exit `0`.

What can go wrong: `Failed to set capabilities ... Operation not permitted` means you
are not root in a namespace that can set file capabilities; run inside
`sandbox.sh lab`.

### 4. Read it back

```bash
getcap /tmp/linux-security-lab/04-04-capability/python3-cap
```

Expected: `/tmp/.../python3-cap cap_net_bind_service=ep`.

What can go wrong: no output means the setcap did not apply or was removed.

### 5. With the capability

```bash
runuser -u alice -- /tmp/linux-security-lab/04-04-capability/python3-cap /tmp/linux-security-lab/04-04-capability/bind80.py
```

Expected: `bound port 80`. Alice is still a normal user; only this binary gained the
one capability.

What can go wrong: still `Permission denied` means the capability is not effective;
check `getcap` and that you ran the copied binary, not `/usr/bin/python3`.

### 6. Remove it

```bash
setcap -r /tmp/linux-security-lab/04-04-capability/python3-cap
```

Expected: no output; `getcap` now prints nothing, and step 2's error returns.

## Observe

`=ep` sets the capability in the **permitted** and **effective** sets. The process
still runs as alice; it holds one power, not the rest of root's powers. The
capability is attached to the file, so anyone who can execute that file gets it —
which is why the file must be root-owned and not writable by anyone else.

## Explain it back

1. Why is one capability safer than `sudo` for the whole interpreter?
2. What would an attacker gain if they could write to `python3-cap`?
3. Why does removing the capability make the same command fail again?

## What breaks if I change this?

Predict, then test only in the container:

- `chmod 777 python3-cap` — what does that do to the security of the capability?
- Add `cap_net_raw` instead. Does port 80 still bind? What extra power did you hand
  out for nothing?
- Run `/usr/bin/python3` (not the copy) as alice. Does it bind? Why not?

## Clean up

```bash
setcap -r /tmp/linux-security-lab/04-04-capability/python3-cap 2>/dev/null || true
./cleanup.sh
exit
```

Expected: capability gone, lab directory removed, container discarded.
