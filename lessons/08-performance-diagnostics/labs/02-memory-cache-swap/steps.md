# Lab 02 — Free, available, cache, and swap

**Tier:** 1 · **Time:** 20 min · **Outcome:** interpret free vs available vs cache and swap.

## Predict

Write in `notes.md`: a program allocates 100 MiB and holds it for 10 seconds. Which
columns change during those 10 seconds: `free`, `available`, `buff/cache`, `used`?
Which one recovers afterwards?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/08-02-memory` and `allocate.py`.
Exit `0`.

### 2. Baseline

```bash
free -h
```

Expected: columns `total used free shared buff/cache available`. `free` is often
small even on a healthy machine; `available` is the useful estimate.

### 3. Kernel counters

```bash
grep -E 'MemTotal|MemFree|MemAvailable|^Cached|SwapTotal|SwapFree' /proc/meminfo
```

Expected: six lines in kB. `MemAvailable` is usually much larger than `MemFree`.

### 4. Allocate 100 MiB

```bash
cd /tmp/linux-security-lab/08-02-memory && python3 allocate.py &
```

Expected: `pid <n> allocated 100 MiB; sleeping 10 s`. The process stays in the
background for 10 seconds.

What can go wrong: `MemoryError` means the machine is already under pressure; record
that and stop.

### 5. Measure during allocation

```bash
free -h
```

Expected: `available` drops by roughly 100 MiB (plus overhead); `used` rises; `free`
may barely move if page cache is present.

What can go wrong: no visible change means the process already exited. Re-run steps
4 and 5 back to back.

### 6. Measure memory pressure (if available)

```bash
cat /proc/pressure/memory 2>/dev/null || echo "no PSI on this kernel"
```

Expected: `some avg10=...` and `full avg10=...` values, or the fallback. Rising
`some` during allocation means tasks are waiting for memory.

### 7. Measure after it exits

```bash
free -h
```

Expected: `available` recovers; `buff/cache` may stay high. That is normal.

## Observe

"Free" memory is RAM doing nothing. Linux uses idle RAM for page cache, so a healthy
machine can show very little `free`. `available` estimates reclaimable memory plus
free. Swap use is a symptom of pressure, not extra capacity.

## Explain it back

1. Why is a small `free` value not automatically a problem?
2. What does `available` include that `free` does not?
3. When does the kernel start swapping, and why is heavy swap bad for latency?

## What breaks if I change this?

Predict, then test with short runs:

- Allocate 500 MiB instead of 100. What happens to `available` and `SwapUsed`?
- Run two allocators at once. Does `available` drop linearly?
- Drop caches (`echo 1 > /proc/sys/vm/drop_caches`) would need root — do **not** run
  it. Predict what it would change instead.

## Clean up

```bash
./cleanup.sh
```

Expected: directory removed. The background process has already exited.
