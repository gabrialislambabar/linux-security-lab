# Lesson 02 — Identity and permission bits

## Goal

Every access decision starts with two questions: **who is asking** and **what does
the file allow**? You will read your own identity, read a mode string without
guessing, predict access before testing it, and recognise the three special bits
that cause most beginner surprises.

## Words you need first

- **User** — a named account with a numeric **UID**. The kernel checks the number,
  not the name.
- **Group** — a named set of users with a numeric **GID**. A user has one primary
  group and any number of **supplementary groups**.
- **Real UID** — who started the process. **Effective UID (EUID)** — the identity
  the kernel uses for permission checks right now. They differ while a setuid
  program runs.
- **Owner / group / other** — the three permission slots on every file. The kernel
  uses the first matching slot, never a combination.
- **Mode** — the nine permission bits plus three special bits, shown as `rwxr-x---`
  or in octal as `750`.
- **`umask`** — the bits the shell removes from the default mode when it creates a
  file (`666`) or directory (`777`).
- **setuid** — an executable runs with the file owner's UID. **setgid** — on a file,
  runs with the file's group; on a directory, new entries inherit the group.
  **sticky** — on a directory, only the file owner may delete or rename their file.

## What you will be able to do

1. Read `id`/`groups` and explain real vs effective UID and supplementary groups.
2. Read `ls -l`/`stat` and compute the access decision for owner, group, and other.
3. Predict a new file's mode from `umask` and choose a safe umask.
4. Explain setuid/setgid/sticky and find them with `find`.

## Order of work

1. `labs/01-who-am-i` — your identity (Tier 0/1, ~15 min)
2. `labs/02-mode-bits` — an allow/deny matrix with three real users (Tier 2, ~25 min)
3. `labs/03-umask-defaults` — predict modes before creating files (Tier 1, ~20 min)
4. `labs/04-special-bits` — setuid, setgid, sticky (Tier 1, ~20 min)
5. `break-it/` — four misconfigured paths to diagnose and fix (Tier 1, ~30 min)

## Safety tier

Labs 01, 03, 04 and the break-it cases write only under
`/tmp/linux-security-lab/`. Lab 02 needs real users and real ownership, so it runs
inside the disposable container. No script changes your host accounts.

Before lab 02:

```bash
./bin/sandbox.sh build
./bin/sandbox.sh lab lessons/02-identity-permissions/labs/02-mode-bits
```

## Before you start

```bash
./bin/preflight.sh
```

Read the tier verdict. If podman/docker is missing, do labs 01, 03, 04 first and
come back to 02 when the container is available.

## When you are done

Tick the Lesson 02 boxes in `PROGRESS.md` only when you can explain each decision
without looking at `CHECK.md`.
