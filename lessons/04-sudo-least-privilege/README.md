# Lesson 04 — sudo and least privilege

## Goal

Learn what `sudo` actually checks, write one narrow sudoers rule safely, and replace
"run the whole service as root" with the smallest privilege that still works: a
dedicated user, one capability, or a systemd sandbox option.

## Words you need first

- **root (UID 0)** — the account with most kernel privileges. Logging in as root
  gives every command that power for the whole session.
- **sudo** — a program that runs **one command** as another user after checking a
  policy, and logs it. Elevation is per command and auditable.
- **sudoers** — the policy file `/etc/sudoers` and drop-ins in `/etc/sudoers.d/`.
  A syntax error can lock you out of administration.
- **visudo** — the only safe editor for sudoers: it locks the file, edits a copy,
  checks syntax, and only then replaces the real file.
- **least privilege** — give a process only the access it needs for the task, for
  only as long as it needs it.
- **service user** — a dedicated account with no login shell that owns one service's
  files and runs its process.
- **capability** — one split-out piece of root's power, such as
  `CAP_NET_BIND_SERVICE` (bind ports below 1024).
- **systemd hardening** — unit options (`NoNewPrivileges=`, `PrivateTmp=`, …) that
  remove privileges from a service without changing its code.

## What you will be able to do

1. Explain sudo vs root and read `sudo -l`.
2. Write a minimal sudoers rule with `visudo` and validate it.
3. Run a service as a dedicated unprivileged user.
4. Replace root with a capability or systemd sandbox options.

## Order of work

1. `labs/01-sudo-vs-root` — read your policy (Tier 0, ~15 min)
2. `labs/02-sudo-l-and-sudoers` — one rule, one command (Tier 2, ~30 min)
3. `labs/03-dedicated-service-user` — a service that is not root (Tier 2, ~25 min)
4. `labs/04-capability-instead-of-root` — one capability (Tier 2, ~25 min)
5. `labs/05-systemd-hardening` — remove privilege with unit options (Tier 3, ~20 min)
6. `break-it/` — four policies and service setups to diagnose (Tier 2, ~30 min)

## Safety tier

- Lab 01 only reads `sudo -l`.
- Labs 02–04 and break-it run inside the disposable container. Sudoers is edited
  with `visudo -f` **there**, never on the host.
- Lab 05 uses only `systemd-run --user` and transient user units.

## Before you start

```bash
./bin/sandbox.sh build     # once
./bin/preflight.sh
```

If no container runtime is available, lab 01 still works; labs 02–04 wait.

## When you are done

Tick Lesson 04 in `PROGRESS.md`. You are done when you can say why a rule is the
smallest one that works, not just that it works.
