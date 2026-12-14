# Lesson 01 — Kernel, Processes, Syscalls

## Goal

In this lesson you look at the three layers every security decision passes through: the
kernel that owns the machine, the processes it schedules, and the system calls that cross
the boundary between them. You will inventory this machine, prove that a thread is not a
process, trace a command down to `execve`, and write a kernel bug report the way a
maintainer expects to receive one.

## Words you need first

- **Kernel.** The program that owns the hardware: it schedules CPU time, hands out memory,
  and decides who may read a file. Everything else, including your shell, runs *under* it.
- **User space.** All the programs you run. User space cannot touch hardware or other
  programs directly; it must ask the kernel.
- **Syscall (system call).** That ask. A syscall is the one controlled door from user space
  into the kernel, for example `openat`, `read`, `write`, `execve`, `clone`.
- **Process.** A running program with its own memory, its own open files, and its own
  identity (user and group IDs). The kernel refers to it by **PID** (process ID).
- **Thread.** A second (or third, or hundredth) place to execute inside *one* process.
  Threads share that process's memory and open files, but each has its own stack and its
  own scheduling identity, a **TID** (thread ID). A process always has at least one thread.
- **`/proc`.** A directory the kernel fakes in memory. `/proc/<pid>/` is a live view of one
  process; `/proc/cpuinfo` and `/proc/meminfo` are views of the machine. Reading it changes
  nothing.
- **`fork` / `clone` / `execve`.** `fork` (under the hood: `clone`) makes a new process.
  `execve` replaces the running program with another one, keeping the same PID. This is how
  your shell runs `ls`: it clones itself, then the child calls `execve("ls")`.
- **Zombie.** A process that has already exited but whose parent has not collected its exit
  status yet. It keeps a PID and a row in `ps` until the parent calls `wait`.
- **`strace`.** A tool that logs every syscall a program makes. It is the cheapest way to
  see user space talking to the kernel.
- **Reproducer.** The smallest set of steps that reliably triggers a bug. Without one, a
  bug report is not actionable.
- **Bisect.** A binary search through kernel versions or commits to find the one that
  introduced a bug. `git bisect` automates it.
- **Trust boundary.** The line between two parties with different privileges, for example
  between an unprivileged user and root. A *security* bug crosses one; a normal bug does not.

## What you will be able to do

1. Inventory kernel, CPU, and memory and say which values are hardware and which are
   kernel-reported. — `labs/01-inventory`
2. Distinguish a process from a thread and show both. — `labs/02-process-vs-thread`
3. Trace a command to `execve`/`clone` with `strace`. — `labs/03-syscall-trace`
4. Describe how a kernel security bug reaches maintainers and write a minimal report.
   — `labs/04-kernel-bug-report`

## Order of work

1. [`labs/01-inventory/`](labs/01-inventory/) — tier 0, read-only. Fill the inventory sheet.
2. [`labs/02-process-vs-thread/`](labs/02-process-vs-thread/) — tier 1. Four threads, one PID.
3. [`labs/03-syscall-trace/`](labs/03-syscall-trace/) — tier 1. `strace` a `bash -c 'ls'`.
4. [`labs/04-kernel-bug-report/`](labs/04-kernel-bug-report/) — tier 0. Write the report.
5. [`break-it/`](break-it/) — tier 1, after the four labs. Three broken scenarios:
   a zombie process, a thread count that lies, and a `/proc` parser bug.

Do them in this order. Lab 03's trace is the evidence you reuse in lab 04, and the break-it
cases use the same `ps` and `/proc` reading skills from lab 02.

## Safety tier

This lesson uses **tier 0** and **tier 1** only.

- **Tier 0** (labs 01 and 04): read-only inspection of the running machine — `uname`,
  `lscpu`, `lsmem`, `cat /proc/...`. Setup only creates a scratch directory with a blank
  worksheet under `/tmp`; nothing on the system changes.
- **Tier 1** (labs 02 and 03, and all of `break-it/`): small Python and shell fixtures that
  write only under `/tmp/linux-security-lab/<lab-id>`. Everything is owned by you, so the
  worst case is deleting your own scratch files.

No container, no root, and no `sudo` is needed anywhere in this lesson. Nothing here
changes `/etc`, users, services, or kernel settings.

## Before you start

Run the preflight check from the project root. It only reads your system.

```bash
./bin/preflight.sh
```

Check for the tools this lesson needs. `strace` is the only one that may be missing; lab 03
tells you exactly what to do then and never installs anything for you.

```bash
command -v strace python3 ps pstree lscpu lsmem stat find
```

If `strace` is missing, lab 03 stops with exit code 3 and prints the pacman line to run
yourself. You can do labs 01, 02, 04 and the `break-it` cases without it.

## When you are done

Tick the four Lesson 01 boxes in [`../../PROGRESS.md`](../../PROGRESS.md) — only when you can
also explain each one without notes. Then move to
[`../02-identity-permissions/`](../02-identity-permissions/).
