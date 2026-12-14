# Linux Security Lab

A hands-on lab for a beginner on Arch Linux (Omarchy). It follows your Week 1
objectives: kernel and processes, permissions, sudo and least privilege, integrity,
capabilities/namespaces/LSMs, services, performance, and Bash automation.

You learn by predicting, running one command, observing real output, and explaining
it back. Every lab has a `CHECK.md` with the exact output that means "correct".

## Start here

```bash
cd linux-security-lab
./bin/preflight.sh
```

`preflight.sh` only reads your system. It tells you which sandbox tier is available
and which tools are missing. Then open `lessons/02-identity-permissions/README.md`
and do `labs/01-who-am-i/`.

## Safety first

Read `SAFETY.md` before your first lab. The short version:

- Read-only inspection on your real machine is safe and expected.
- Any change to ownership, users, sudoers, capabilities, or services happens in a
  **disposable rootless container** at `/tmp` or inside the container.
- No script here calls `sudo` on your host. Ever.
- Every `setup.sh` has a matching `cleanup.sh`. Both are guarded to touch only
  `/tmp/linux-security-lab/...`.
- IMA, SELinux, and AppArmor **enforcement** are never changed on the host. The
  optional `vm/` folder explains how to practice that in a VM.

## Directory map

```text
README.md          this file
SAFETY.md          the rules and the sandbox tiers
GLOSSARY.md        every term, defined once
PROGRESS.md        checklist of every outcome and its test
bin/               preflight, sandbox, verification helpers
external/          cloned practice repos, with licence and read-before-run notes
lessons/NN-name/   README, notes template, resources, quiz, labs/, break-it/
capstone/          randomized permission/ownership audit with self-check
vm/                optional VM notes for LSM/IMA enforcement
```

Each lesson folder:

```text
README.md      goal, plain-words explanation, order of work
notes.md       command / what it did / what I learned
resources.md   1-2 videos and 1-2 readings, each with a reason
quiz.md        5 questions, answers at the bottom
labs/NN-name/  setup.sh, steps.md, CHECK.md, cleanup.sh
break-it/      deliberately broken setups to diagnose and fix
```

## How a lab works

1. **Predict.** Write your answer before you run anything. Wrong predictions are
   the useful part; they show where your model is incomplete.
2. **Run.** One command at a time. `steps.md` gives the expected output and what
   usually goes wrong.
3. **Observe.** Compare with `CHECK.md`. Do not move on if it differs; read the
   "if you see X instead" line.
4. **Explain.** Answer the "Explain it back" prompt in `notes.md` in your own words.
5. **Break it.** Answer "What breaks if I change this?" before trying the change.
6. **Clean up.** Run `./cleanup.sh`. Nothing should survive in `/tmp`.

`CHECK.md` files contain expected values, not a score. They are written so you can
tell the difference between "the command worked" and "I understood the output".

## Sandbox tiers

`bin/preflight.sh` picks the highest tier you can use.

| Tier | Where | Used for | Needs |
|---|---|---|---|
| 0 | host, read-only | `id`, `ls -l`, `stat`, `getfacl`, `sudo -l`, `namei`, `capsh`, `lsns`, `systemctl status` | nothing |
| 1 | host `/tmp` | mode bits, umask, sticky/setgid, hashes, strace, Bash | nothing |
| 2 | rootless container | users/groups, ownership, ACL-as-user, sudoers, capabilities, capstone | podman or docker |
| 3 | user systemd | services, logs, ports, performance | systemd user session |
| 4 | QEMU VM | LSM/IMA enforcement only | qemu + an image, optional |

Build the container image once:

```bash
./bin/sandbox.sh build
```

That downloads an Arch Linux base image and installs `sudo`, `acl`, `libcap`,
`strace`, `procps-ng`, `iproute2`, and friends **inside the image**. It does not
install anything on your host.

## Tools

Already present on this machine: podman, docker, unshare, systemd user units, ACL
tools, `capsh`, `getcap`, `lsns`.

Missing and useful (install only if you choose to):

```bash
sudo pacman -S strace shellcheck stress-ng htop
```

The labs that use a missing tool say so and provide a fallback. They do not install
packages for you.

## Moving the folder

All paths are relative, so this works:

```bash
mv ~/Projects/kernel-practice/linux-security-lab ~/linux-security-lab
cd ~/linux-security-lab && ./bin/preflight.sh
```

## What "done" looks like

By the end you can read `id`, `ls -l`, `stat`, `getfacl`, `sudo -l`, and `namei -l`
and explain every access decision; write a minimal sudoers rule; replace root with
a dedicated user, a capability, or systemd options; verify integrity with hashes
and signatures; show your capabilities, namespaces, and LSMs; and describe how a
kernel security bug reaches maintainers.

Track it in `PROGRESS.md`.
