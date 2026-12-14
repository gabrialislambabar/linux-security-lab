# Lesson 06 — Capabilities, namespaces, and LSMs

## Goal

See the three kernel mechanisms that sit around ordinary permissions: capabilities
(split-up root), namespaces (private views of global resources), and Linux Security
Modules (extra policy hooks). You will inspect all three without turning anything on.

## Words you need first

- **Capability** — one piece of root's power, named `CAP_*`. A process can hold a
  capability without holding all of root.
- **Permitted / effective / bounding set** — what the process may use, what it is
  using now, and the maximum it could ever gain.
- **Namespace** — a private view of a global resource: PIDs, mounts, network,
  hostname (UTS), users, cgroups.
- **User namespace** — maps UIDs inside to different UIDs outside. `unshare -Ur`
  maps your UID to 0 inside; you are not root outside.
- **LSM (Linux Security Module)** — a kernel framework for extra access checks after
  the normal permission check. Examples: capability, Landlock, Yama, AppArmor,
  SELinux, IMA, EVM.
- **DAC vs MAC** — DAC is the owner-decides model (`rwx` bits and ACLs). MAC is a
  policy an administrator sets that even the owner cannot override.
- **securityfs** — the `/sys/kernel/security/` interface where LSMs report state.

## What you will be able to do

1. Enumerate and decode process and file capabilities.
2. Create an unprivileged user namespace where UID 0 is not host root.
3. Inspect PID, mount, network, and UTS namespaces.
4. Show which LSMs are active, in what mode, and explain DAC vs MAC.

## Order of work

1. `labs/01-capability-surface` — read your own capabilities (Tier 0, ~15 min)
2. `labs/02-userns-unshare` — UID 0 inside, yourself outside (Tier 1, ~20 min)
3. `labs/03-namespace-map` — compare namespace inodes (Tier 1, ~20 min)
4. `labs/04-lsm-status` — what is active, read-only (Tier 0, ~15 min)
5. `break-it/` — three over-privileged or leaky setups (Tier 2, ~30 min)

## Safety tier

Labs 01 and 04 only read `/proc` and `/sys`. Lab 02 uses `unshare -U`, which is
explicitly allowed. Lab 03 uses `unshare -Urn` (a user namespace first, then a network namespace, because
creating a network namespace needs privilege). The break-it cases run in the
disposable container because they use file capabilities and a second user.

Nothing here enables, disables, or enforces AppArmor/SELinux/IMA. Enforcement is only
in the optional VM.

## Before you start

```bash
./bin/preflight.sh
```

`capsh`, `getcap`, `setcap`, `lsns`, and `unshare` are present on this machine. If
`unshare -Ur` is blocked, labs 02–03 will say so; do them in the container instead.

## When you are done

Tick Lesson 06 in `PROGRESS.md`. You are done when you can point at a process and say
which capabilities, namespaces, and LSM policy apply to it.
