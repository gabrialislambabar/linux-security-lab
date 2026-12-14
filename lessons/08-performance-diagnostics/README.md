# Lesson 08 — Performance and resource diagnostics

## Goal

When a machine feels slow, decide **which resource** is responsible using evidence:
CPU, memory, or disk I/O. You will separate utilization (how busy) from saturation
(waiting in a queue), and prove a bottleneck with two numbers rather than a guess.

## Words you need first

- **CPU utilization** — the percentage of time a CPU is doing work, as opposed to
  idle. High utilization is not automatically a problem.
- **Load average** — the average number of tasks that are runnable **or** waiting in
  uninterruptible sleep (usually disk I/O) over 1, 5, and 15 minutes. It is not a
  percentage and not CPU-only.
- **Run queue** — tasks ready to run but waiting for a CPU.
- **Uninterruptible sleep (`D`)** — a task waiting for I/O that cannot be
  interrupted. Too many `D` tasks raise load without raising CPU usage.
- **Page cache** — free RAM used to cache file contents. It is reclaimable, so
  "free" memory looking small is normal.
- **Available memory** — an estimate of how much memory a new workload can use
  without swapping. Look at this, not `free`.
- **Swap** — disk space used as overflow for memory. Heavy swap means memory
  pressure, not extra RAM.
- **Throughput vs latency** — how much work per second vs how long one operation
  takes. A disk can have free capacity and still be saturated.
- **I/O wait (`wa`)** — CPU time spent waiting for I/O. Useful as a hint, not proof.
- **cgroup** — a kernel group that limits CPU, memory, and I/O for processes.
- **USE method** — for each resource check **U**tilization, **S**aturation,
  **E**rrors. A checklist, not a tool.

## What you will be able to do

1. Distinguish CPU utilization from load average.
2. Interpret free vs available vs cache and swap.
3. Distinguish disk capacity from disk I/O saturation.
4. Run a controlled workload under cgroup limits and name the bottleneck from two
   measurements.

## Order of work

1. `labs/01-cpu-vs-load` — load rises without 100% CPU (Tier 1, ~20 min)
2. `labs/02-memory-cache-swap` — free vs available (Tier 1, ~20 min)
3. `labs/03-disk-capacity-vs-io` — capacity stays flat, I/O moves (Tier 1, ~20 min)
4. `labs/04-controlled-workload` — cgroup limits (Tier 3, ~20 min)
5. `break-it/` — three short hog scenarios (Tier 1, ~25 min)

## Safety tier

Tier 1 workloads run under `/tmp/linux-security-lab/` and are short and
`timeout`-bounded. Tier 3 uses `systemd-run --user` scopes. No sudo, no system
units, no permanent tuning.

`stress-ng` is not required. The labs use Bash loops, `dd`, and Python, which are
already installed. If you install `stress-ng` later, it is optional.

## Before you start

```bash
./bin/preflight.sh
```

If `vmstat` or `free` is missing, install `procps-ng` only if you choose to.

## When you are done

Tick Lesson 08 in `PROGRESS.md`. A pass means you can point at two measurements and
say "CPU", "memory", or "I/O" without hedging.
