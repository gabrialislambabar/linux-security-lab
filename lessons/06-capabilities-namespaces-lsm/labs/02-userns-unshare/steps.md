# Lab 02 — UID 0 inside is not root outside

**Tier:** 1 · **Time:** 20 min · **Outcome:** create an unprivileged user namespace where UID 0 is not host root.

## Predict

Write in `notes.md`: inside `unshare -Ur`, `id` says `uid=0`. If you create a file
there, who owns it on the host? Can you write to `/etc/passwd` on the host?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/06-02-userns`. Exit `0`.

If it fails: `run this as your normal user` means you are root.

### 2. Your host UID

```bash
id -u
```

Expected: your real UID, for example `1000`.

### 3. Enter the namespace

```bash
unshare -Ur bash -c 'id; touch /tmp/linux-security-lab/06-02-userns/inside; stat -c "%u:%g %n" /tmp/linux-security-lab/06-02-userns/inside'
```

Expected: `uid=0(root) gid=0(root)`, then `0:0 /tmp/.../inside`. Inside the
namespace, the kernel shows you as UID 0.

What can go wrong: `unshare: unshare failed: Operation not permitted` means
unprivileged user namespaces are restricted. Stop and do this lab in the container
(`./bin/sandbox.sh shell`); do not change the host sysctl.

### 4. Check from outside

```bash
stat -c '%u:%g %n' /tmp/linux-security-lab/06-02-userns/inside
```

Expected: `1000:1000` (your real UID/GID), not `0:0`. The file was never owned by
host root.

What can go wrong: if it shows `0:0`, you ran the previous command as real root, or
the filesystem collapsed the mapping unexpectedly. Re-check `id -u` in the same
shell.

### 5. Read the mapping

```bash
unshare -Ur cat /proc/self/uid_map
```

Expected: `0 1000 1` — one UID, 0 inside maps to 1000 outside.

What can go wrong: the numbers vary; the shape is three fields: inside-ID,
outside-ID, count.

## Observe

A user namespace changes the identity **translation**, not the host's ownership. The
kernel maps your real UID to 0 inside; permission checks against host files still use
the mapped outside UID. This is why `unshare -Ur` is safe and why it cannot edit
root-owned host files.

## Explain it back

1. What do the three numbers in `uid_map` mean?
2. Why can you not read a root-owned `600` file on the host from inside the
   namespace?
3. What is the difference between UID 0 in a namespace and real root?

## What breaks if I change this?

Predict, then test:

- Create a file inside the namespace with `chmod 600`. Can your host user read it?
- Run `unshare -Ur id` twice. Is the UID the same? Is the namespace the same?
- Run `unshare -U` without `-r`. What UID do you get, and why is it useless for most
  work?

## Clean up

```bash
./cleanup.sh
```

Expected: scratch directory (including `inside`) removed.
