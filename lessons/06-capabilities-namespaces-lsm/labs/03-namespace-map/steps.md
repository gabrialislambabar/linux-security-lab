# Lab 03 — Map the namespaces

**Tier:** 1 · **Time:** 20 min · **Outcome:** inspect PID, mount, network, and UTS namespaces.

## Predict

Write in `notes.md`: if you run `unshare -n`, does `ps` see fewer processes? Does
`ip link` see fewer interfaces? Which namespace controls which?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: lab directory printed. Exit `0`.

### 2. Your current network namespace

```bash
readlink /proc/self/ns/net
```

Expected: `net:[4026531840]` (the number varies). This is the inode that identifies
your network namespace.

What can go wrong: `No such file` means `/proc` is not mounted; stop and check.

### 3. A new network namespace

```bash
unshare -Urn bash -c 'readlink /proc/self/ns/net; ip link show'
```

Expected: a **different** `net:[...]` inode, then only `1: lo: ...`. There is no
`eth0`, because the new namespace starts with only loopback. `-U` creates a user
namespace first; that is what gives an unprivileged process the `CAP_SYS_ADMIN` it
needs to create the network namespace.

What can go wrong: `unshare -n` alone prints `Operation not permitted` for a normal
user. Add `-U` (or run it inside the container). Do not change host sysctls.

### 4. UTS namespace (hostname)

```bash
unshare -u bash -c 'hostname; hostname lab-ns; hostname'
```

Expected: your host name, then `lab-ns`, then `lab-ns`. The host name outside does
not change.

What can go wrong: `hostname: Operation not permitted` means the namespace was not
created; check the `unshare` command.

### 5. PID namespace and `/proc`

```bash
unshare -Urpf --mount-proc bash -c 'echo pid=$$; ps -eo pid,comm'
```

Expected: `pid=1` (or a small number) and a very short process list. `-p` creates the
PID namespace, `-f` forks into it, `--mount-proc` gives it a matching `/proc`.

What can go wrong: without `--mount-proc`, `ps` still reads the host `/proc` and shows
host processes — that is the break-it case later, not a failure here.

### 6. List all namespaces

```bash
lsns -t net | head
```

Expected: a table of network namespaces with NPROCS and PID columns. Your new shell
is gone by now; the host namespace remains.

## Observe

Namespaces give a process a different **view** of one resource. They do not change
file ownership or capabilities by themselves. A PID namespace only hides processes
from PID lookup/signals; `/proc` must be mounted inside it to see the new view.

## Explain it back

1. Which namespace changes the hostname?
2. Why does `unshare -n` show only `lo`?
3. What does `--mount-proc` add to a PID namespace?

## What breaks if I change this?

Predict, then test:

- `unshare -Urn ip addr` without a shell — does the interface list match?
- `unshare -u hostname lab-ns` without a shell — does the host name change outside?
- `unshare -p --fork bash -c 'ps -e'` without `-Ur` — what error do you get as a
  normal user?

## Clean up

```bash
./cleanup.sh
```

Expected: scratch directory removed. No host namespace changed.
