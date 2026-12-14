# Lab 01 — Who am I?

**Tier:** 1 · **Time:** 15 min · **Outcome:** read `id`/`groups` and explain real vs effective UID and supplementary groups.

## Predict

Write in `notes.md` before running:

1. Is your username stored in the kernel? What does the kernel actually check?
2. If `id` shows `uid=1000` and `euid=0`, which one decides whether you can write
   `/etc/passwd`?
3. Which group on Arch usually grants `sudo` rights, and is it automatic?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/02-01-who-am-i`, then a list of
commands. Exit status `0`.

If it fails: `run this as your normal user` means you are root. Exit that shell.
`invalid lab id` means the script is in the wrong directory.

### 2. Your identity

```bash
id
```

Expected: one line like `uid=1000(gabrial) gid=1000(gabrial)
groups=1000(gabrial),998(wheel)`. Exit status `0`.

What can go wrong: `id: cannot find name for user ID 1000` means the passwd database
is inconsistent (or you are in a namespace). Record the numbers; the numbers are
what the kernel uses.

### 3. The numbers separately

```bash
id -u; id -g; id -G
```

Expected: three lines: your UID, your primary GID, then a space-separated list of
all GIDs including supplementary ones.

What can go wrong: if `id -G` shows only one number, you have no supplementary
groups. That is normal on a fresh account and is not an error.

### 4. Group names

```bash
groups
```

Expected: your primary group name followed by supplementary names, e.g.
`gabrial wheel`.

What can go wrong: a name you do not recognise is probably a package group
(`audio`, `video`, `input`). Look it up with `getent group <name>`.

### 5. What does `wheel` mean here?

```bash
getent group wheel
```

Expected: `wheel:x:998:gabrial` (the GID and members vary). If your name is in the
member list, you are in `wheel`.

What can go wrong: an empty member list is fine — membership may come from
`/etc/group` or a directory service; check `id -G` instead of guessing.

### 6. Namespace identity (optional)

```bash
unshare -Ur bash -c 'id; echo outside=$(id -u)'
```

Expected: `uid=0(root) gid=0(root)` inside, then `outside=1000` (your real UID).
The `0` is root **only inside that namespace**.

What can go wrong: `unshare: unshare failed: Operation not permitted` means
unprivileged user namespaces are restricted. Skip this step and say so in
`answers.md`; it does not block the lesson.

## Observe

Fill `answers.md`. The important distinction: `id -u` is your **real** UID; `id`
shows the effective identity the kernel will use for the next check. In a normal
shell they match. They differ inside a setuid program or a user namespace.

## Explain it back

1. Which number does the kernel use when you open a file — the name, the real UID,
   or the effective UID?
2. Why can two processes with the same real UID make different access decisions?
3. What does `wheel` membership actually grant on Arch, and where is that policy
   written?

## What breaks if I change this?

A user namespace maps your UID to 0 inside. What would `chown root:root file` do to
a file created in that namespace, as seen from the host? Predict, then check with
`ls -ln` outside. (Do this only inside the namespace's `/tmp` copy.)

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/02-01-who-am-i`. Copy answers into
`notes.md` first.
