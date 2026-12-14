# Lab 04 — A controlled workload under cgroup limits

**Tier:** 3 · **Time:** 20 min · **Outcome:** run a workload under cgroup limits and name the bottleneck from two measurements.

## Predict

Write in `notes.md`: `CPUQuota=50%` on a 4-CPU machine means 50% of **what**? What
will `MemoryMax=256M` do when the process tries to allocate 300 MiB?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: lab directory printed, exit `0`.

If it fails: `no systemd user manager` means use a desktop session, not a bare TTY.

### 2. Start with limits

```bash
systemd-run --user --unit=lab-limited --property=CPUQuota=50% --property=MemoryMax=256M sleep 120
```

Expected: `Running as unit: lab-limited.service`. Exit `0`.

What can go wrong: `Access denied` means the user manager refuses a property; remove
that property and record the refusal. Do not use sudo.

### 3. Read the limits back

```bash
systemctl --user show lab-limited -p CPUQuotaPerSecUSec -p MemoryMax -p CPUUsageNSec -p MemoryCurrent
```

Expected: `CPUQuotaPerSecUSec=500ms` (this systemd formats it as `500ms`; older
versions print `500000`) — 500 ms of CPU per second, 50% of one core.
`MemoryMax=268435456` (256 MiB), and usage counters.

What can go wrong: `CPUQuotaPerSecUSec=infinity` means the quota was not applied.

### 4. Run a CPU burn inside a 25% scope

```bash
systemd-run --user --scope --unit=lab-burn --property=CPUQuota=25% timeout 8 bash -c 'while :; do :; done'
```

Expected: the command runs for about 8 seconds; no output. The scope limits it to 25%
of one CPU.

What can go wrong: `--scope` with `--unit` may be refused on older systemd; use the
service form from step 2 instead.

### 5. Measure CPU time used

```bash
systemctl --user show lab-burn -p CPUUsageNSec 2>/dev/null || echo "scope already exited"
```

Expected: a CPUUsageNSec value small relative to 8 seconds of wall time. At 25% of one
core, expect roughly 2 seconds of CPU time, not 8.

What can go wrong: the scope exits before you read it; that is fine. Use the value
from `top`/`ps` during the run instead.

### 6. Stop the long unit

```bash
systemctl --user stop lab-limited
```

Expected: no output; `is-active` prints `inactive`.

## Observe

A cgroup limit is enforced by the kernel, not by the program. `CPUQuota=50%` is a
**per-core** fraction; the machine-wide percentage depends on CPU count. `MemoryMax`
causes allocation failure or reclaim, not a silent slowdown. Two numbers — wall time
and `CPUUsageNSec`, or `MemoryCurrent` and `MemoryMax` — tell you which limit bound
the workload.

## Explain it back

1. What does `CPUQuotaPerSecUSec=500000` mean in plain words?
2. How would you prove a workload was memory-limited rather than CPU-limited?
3. Why does the program not need to cooperate with the limit?

## What breaks if I change this?

Predict, then test:

- Set `CPUQuota=10%` and run the 8-second burn. How much CPU time is used?
- Set `MemoryMax=64M` and allocate 100 MiB. What does the process see?
- Remove both properties. Which measurement changes first?

## Clean up

```bash
systemctl --user stop lab-limited 2>/dev/null || true
systemctl --user reset-failed lab-limited 2>/dev/null || true
./cleanup.sh
```

Expected: no `lab-limited` unit, lab directory removed. No system unit touched.
