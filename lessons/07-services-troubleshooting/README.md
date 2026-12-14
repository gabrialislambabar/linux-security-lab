# Lesson 07 — Services and troubleshooting

## Goal

You will diagnose a Linux service the way an operator does: read the unit that
defines it, read the journal that records what happened, and prove which process
owns which socket. By the end you can point at the one line that failed and name
the smallest fix, using only your own user account and your own user services.

## Words you need first

**Service.** A program that keeps running in the background so something else can
use it: a print queue, a database, a web server.

**systemd.** The program that starts and supervises services on this machine. It
also collects their logs. You talk to it with `systemctl`.

**Unit.** One thing systemd manages. A unit is described by a plain text file with
sections like `[Unit]` and `[Service]`, and a suffix that says what it is. A
**service unit** ends in `.service`; a **socket unit** ends in `.socket`; a
**target** ends in `.target` and is just a named group of other units.

**Unit file.** The file on disk that defines a unit, normally
`/etc/systemd/system/<name>.service` for system services. Reading it is harmless.

**User unit / user manager.** Every logged-in user gets their own private systemd
instance, the "user manager". It runs the units in `~/.config/systemd/user/` and
you control it with `systemctl --user`. A user unit runs **as you**: it cannot and
does not change user, and it is completely separate from the system manager that
runs services for the whole machine.

**System unit.** A unit owned by the system manager (`systemctl`, no `--user`).
Those belong to root. This lesson never starts, stops, or edits one.

**Transient unit.** A unit that exists only in the running manager and is created
by `systemd-run`. It has no file on disk, it disappears when it stops, and it is
perfect for short experiments.

**`ExecStart=`.** The property that names the exact program and arguments systemd
runs. It must be an absolute path. If the path does not exist, the unit fails
before your program ever starts.

**Dependency.** `Requires=` means "if that unit is not running, this one must not
run". `After=` only means "start me later than that one"; it does not start
anything and it does not fail if the other unit is absent.

**Target.** A unit that does nothing itself and groups other units. `default.target`
is the user-manager equivalent of "booted".

**Journal.** systemd's log store. `journalctl` reads it; `journalctl --user -u
<unit>` shows one user unit's entries, newest last.

**Exit status / result.** The number a process returns when it ends (`0` = success).
systemd stores it and prints it as `status=N`. A special case: `203/EXEC` means
systemd could not execute the binary at all, usually a wrong path or a
non-executable file.

**Socket, port, loopback.** A **socket** is one end of a network conversation. A
server **listens** on a (address, port) pair. **Port 8080** is an arbitrary
high-numbered port reserved for local use. **Loopback** (`127.0.0.1`) is the
machine talking to itself; nothing outside can reach it.

**PID.** The number the kernel gives a running process. It is how you link a
socket to the program that owns it.

## What you will be able to do

- I can read unit state, `ExecStart`, user, and dependencies.
- I can use journal evidence to find the failure cause and exit code.
- I can map a listening socket to its process and route.
- I can diagnose and repair a broken user service without sudo.

## Order of work

1. [labs/01-unit-anatomy/steps.md](labs/01-unit-anatomy/steps.md) — tier 3. Build a
   transient unit and read its fields.
2. [labs/02-logs-as-evidence/steps.md](labs/02-logs-as-evidence/steps.md) — tier 3.
   Make a unit fail on purpose and pull the exit code out of the journal.
3. [labs/03-network-ports/steps.md](labs/03-network-ports/steps.md) — tier 1. Start a
   server, then match socket, PID, address, and route.
4. [labs/04-break-fix-service/steps.md](labs/04-break-fix-service/steps.md) — tier 3.
   A real broken unit; diagnose it and make `is-active` say `active`.
5. Break it yourself, without instructions:
   [01-bad-execstart](break-it/01-bad-execstart/README.md),
   [02-port-conflict](break-it/02-port-conflict/README.md),
   [03-wrong-unit-user](break-it/03-wrong-unit-user/README.md),
   [04-missing-dependency](break-it/04-missing-dependency/README.md). Build all four
   with `break-it/setup.sh`, answer the questions, then `break-it/cleanup.sh`.

## Safety tier

This lesson uses **tier 3** (user systemd) for labs 1, 2, and 4, and **tier 1**
(`/tmp` only) for lab 3.

- Tier 3 is the only way to see real unit state, and the risk is contained by using
  `systemd-run --user` and `systemctl --user` only. Every unit this lesson creates is
  named `lab-*` and lives in `~/.config/systemd/user/`, and every `cleanup.sh` stops
  it, resets it, and runs `systemctl --user daemon-reload`.
- No script here calls `sudo`, and no lab touches a system unit. `User=` in a user
  unit is impossible by design — the user manager would refuse it — so you can never
  accidentally start something as root.
- Tier 1 covers the socket lab because starting your own localhost server and
  listing your own sockets needs no privileges at all.

## Before you start

```bash
cd ~/Projects/kernel-practice/linux-security-lab
./bin/preflight.sh
```

`preflight.sh` only reads. Then confirm your user manager answers — if this prints
`running` (or even `degraded`), tier 3 is available:

```bash
systemctl --user is-system-running
```

No container build is needed for this lesson. Read `SAFETY.md` once before lab 1.

## When you are done

Tick the four Lesson 07 boxes in `PROGRESS.md` — but only after each `CHECK.md`
passes and you can explain the result without notes.
