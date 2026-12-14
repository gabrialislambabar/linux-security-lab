# Lab 03 — Run the service as a dedicated user

**Tier:** 2 · **Time:** 25 min · **Outcome:** run a service as a dedicated unprivileged user.

## Predict

Write in `notes.md`:

1. If the process runs as root, what can a bug in it do to the whole container?
2. Which access does this service actually need? (Read one file, bind one high port.)
3. Why is a login shell disabled for a service user?

## Run

```bash
./bin/sandbox.sh lab lessons/04-sudo-least-privilege/labs/03-dedicated-service-user
```

Expected: setup prints the lab path and the start command. You get a root shell.

### 1. Start it as `svc-lab`

```bash
runuser -u svc-lab -- python3 /tmp/linux-security-lab/04-03-service-user/server.py &
```

Expected: your shell prints a job number and PID; the server starts and waits. Exit
status of the launch is `0`.

What can go wrong: `Address already in use` means something else has port 8081.
Choose another port in `server.py` and in the `ss` command.

### 2. Prove who owns the process

```bash
ps -o user=,pid=,comm= -C python3
```

Expected: one line starting with `svc-lab`, not `root`.

What can go wrong: if it says `root`, you started it without `runuser`. Kill it with
`pkill -u svc-lab` and repeat step 1.

### 3. Prove the listener belongs to it

```bash
ss -tlnp | grep 8081
```

Expected: `LISTEN 0 ... 127.0.0.1:8081 ... users:(("python3",pid=...,fd=...))`.

What can go wrong: no line means the process died. Check the terminal/job output.

### 4. Read the service's file as the service user

```bash
runuser -u svc-lab -- cat /tmp/linux-security-lab/04-03-service-user/service-data.txt
```

Expected: the sentence in the file. `svc-lab` owns it and has read permission.

What can go wrong: `Permission denied` means the file owner/mode were changed; reset
with `chown svc-lab:svc-lab` and `chmod 640`.

### 5. Stop it

```bash
pkill -u svc-lab
```

Expected: no output; the next `ps -o user= -C python3` shows nothing for `svc-lab`.

What can go wrong: `pkill` also matches nothing and returns `1`; that means it was
already stopped.

## Observe

The process, its file, and its port all belong to `svc-lab`. The service never had
root's identity, so a bug in it cannot rewrite `/etc`, load a kernel module, or read
another user's home.

## Explain it back

1. What three things did the dedicated user separate?
2. Why is `chmod 600` on the data file not a substitute for a service user?
3. What would you have to add if the service needed port 80 instead of 8081?

## What breaks if I change this?

Predict, then test inside the container:

- `chown root:root service-data.txt` and keep mode `640`; can `svc-lab` still read it?
- Run the same server as root. Which of the three proofs changes?
- Add `SupplementaryGroups=` or a `User=` unit option: which one is least privilege?

## Clean up

```bash
pkill -u svc-lab
./cleanup.sh
exit
```

Expected: the process stops, the directory is removed, the container is discarded.
