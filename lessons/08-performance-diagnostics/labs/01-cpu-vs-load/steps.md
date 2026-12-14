# Lab 01 — CPU utilization is not load average

**Tier:** 1 · **Time:** 20 min · **Outcome:** distinguish CPU utilization from load average.

## Predict

Write in `notes.md`: on this machine's CPU count, if you start two CPU burners, what
will load average do? Will `vmstat` show 100% CPU? Will load equal the number of
burners immediately?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/08-01-cpu-vs-load` and `burn.sh`.
Exit `0`.

### 2. Idle load

```bash
cat /proc/loadavg
```

Expected: three numbers, then a running/total task count and the last PID. The first
three are the 1/5/15-minute load averages.

### 3. Idle CPU

```bash
vmstat 1 5
```

Expected: five rows, one per second. Look at `r` (runnable), `b` (blocked), `id`
(idle), and `wa` (I/O wait). On an idle desktop, `id` is high.

What can go wrong: `vmstat: command not found` means procps-ng is absent; use `top`
and `/proc/loadavg` instead.

### 4. Start two burners

```bash
cd /tmp/linux-security-lab/08-01-cpu-vs-load
```

Expected: no output; your prompt now shows the lab directory.

```bash
for i in 1 2; do ./burn.sh & done
```

Expected: two background job numbers. The burners stop by themselves after 15
seconds.

What can go wrong: `timeout: command not found` means coreutils is broken; stop.

### 5. Measure under load

```bash
vmstat 1 5
```

Expected: `r` around 2 (or more), `id` lower, `us`/`sy` higher. On a 4-CPU machine,
100% of one CPU is only 25% of total capacity.

What can go wrong: `r` stays 0 means the burners already exited; rerun step 4 and this
step together.

### 6. Load while busy

```bash
cat /proc/loadavg
```

Expected: the 1-minute average rises toward 2. The 15-minute average barely moves
because it is a long window.

### 7. Top CPU processes

```bash
ps aux --sort=-%cpu | head -6
```

Expected: the two `bash`/`timeout` burners near the top while they run.

## Observe

Load counts **tasks that want a CPU or are blocked on I/O**, not "percent CPU". Two
burners on a 4-CPU box raise load toward 2 while total CPU utilization is near 50%.
High load with low `us` and high `wa` points at I/O, not CPU.

## Explain it back

1. Why does load rise immediately but the 15-minute average lag?
2. What does `b` in `vmstat` mean, and how can it raise load without using CPU?
3. On this machine, what load would mean "more runnable work than CPUs"?

## What breaks if I change this?

Predict, then test with the 15-second burners:

- Run four burners on a 4-CPU machine. What happens to `r`, `id`, and load?
- Run `dd` to a file and watch `wa` and `b` instead. Does load rise the same way?
- `nice -n 19 ./burn.sh` — does `r` change? Does the process get less CPU?

## Clean up

```bash
pkill -f '/tmp/linux-security-lab/08-01-cpu-vs-load/burn.sh' 2>/dev/null || true
./cleanup.sh
```

Expected: no burner processes, directory removed.
