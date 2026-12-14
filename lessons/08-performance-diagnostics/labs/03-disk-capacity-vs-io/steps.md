# Lab 03 — Capacity is not I/O performance

**Tier:** 1 · **Time:** 20 min · **Outcome:** distinguish disk capacity from disk I/O saturation.

## Predict

Write in `notes.md`: `/tmp` is 40% full. You write a 200 MiB file. Does that prove the
disk is fast or slow? Which tool tells you the disk is busy?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/08-03-disk-io`. Exit `0`.

### 2. Capacity before

```bash
df -h /tmp
```

Expected: filesystem, size, used, available, use%, mount point. Record `Avail` and
`Use%`.

### 3. I/O before

```bash
vmstat 1 5
```

Expected: `bi`/`bo` near zero on an idle system, `wa` low.

### 4. Start a bounded write

```bash
cd /tmp/linux-security-lab/08-03-disk-io && timeout 20 dd if=/dev/zero of=big.bin bs=1M count=200 conv=fdatasync status=progress &
```

Expected: a background PID; progress lines appear. The file is 200 MiB when done, or
the `timeout` stops it after 20 seconds.

What can go wrong: `No space left on device` means `/tmp` is too small; use
`count=50` and record why.

### 5. Watch I/O while it runs

```bash
vmstat 1 5
```

Expected: `bo` rises sharply (blocks written), `wa` may rise, `id` may fall. The
numbers describe **activity**, not free space.

What can go wrong: if `dd` already finished, rerun step 4 and this step together with a
larger count.

### 6. Capacity after

```bash
df -h /tmp
```

Expected: `Used` up by about 200 MiB and `Avail` down. A single write barely changes
capacity but can saturate the device for its duration.

### 7. Latency hint

```bash
cat /proc/pressure/io 2>/dev/null || echo "no PSI on this kernel"
```

Expected: `some`/`full` averages, or the fallback. `some` rising during writes means
tasks are waiting on I/O.

## Observe

`df` answers "is there room?". `vmstat`/PSI answer "is the device keeping up?".
A disk can be 10% full and still saturated; a disk can be 95% full and idle. Never
diagnose I/O speed from `df`.

## Explain it back

1. Which measurement proves saturation: `df` use%, `bo`, or `wa`? Explain.
2. Why does `wa` alone not prove a specific disk is the bottleneck?
3. What does `conv=fdatasync` change about when `dd` returns?

## What breaks if I change this?

Predict, then test:

- `count=50` instead of 200: does `bo` change or just the duration?
- Write to a different filesystem (if you have one): does capacity differ from speed?
- Run two `dd`s at once: what happens to `wa` and the per-process throughput?

## Clean up

```bash
pkill -f '/tmp/linux-security-lab/08-03-disk-io' 2>/dev/null || true
./cleanup.sh
```

Expected: `big.bin` removed with the directory. Check `df` after; space is returned.
