# Lab 01 — Inventory the Kernel, CPU, and Memory

**Tier:** 0 · **Time:** 15–20 min · **Outcome:** you can inventory kernel, CPU, and memory
and say which values are hardware and which are kernel-reported.

## Predict

Write your answers in `notes.md` before you run anything:

1. Will `uname -r` and the `Model name` in `lscpu` change if you reboot? Which one changes
   when you update the kernel package?
2. Is `MemTotal` in `/proc/meminfo` equal to the RAM you bought? If not, is it bigger or
   smaller, and why?
3. `lscpu` prints `CPU max MHz`, `/proc/cpuinfo` prints `cpu MHz`. Which one will be the same
   after you run it twice, and which one will move?

## Run

Run every command from this lab's directory
(`lessons/01-kernel-processes-syscalls/labs/01-inventory/`). All of them are read-only.

### 1. Setup

```bash
./setup.sh
```

Expected: three or four lines, the first of which is
`Lab directory: /tmp/linux-security-lab/01-01-inventory`, then `Created
/tmp/linux-security-lab/01-01-inventory/inventory-sheet.md`, then a list of commands to run.
Exit status `0`.

If it fails: `ERROR: run this as your normal user, not root` means you are root — exit the
root shell and run it as yourself. `ERROR: missing '...'` means a base tool is absent; run
`./bin/preflight.sh` to see what is missing and do not continue until it is resolved.

### 2. Kernel release

```bash
uname -r
```

Expected: one line, one word, no spaces — a version with one or two dots and a distro suffix,
for example `7.3.6-15-omarchy`. Exit status `0`.

What can go wrong: if you see `Linux hostname 7.3.6 ... x86_64 GNU/Linux` you ran `uname -a`.
That is the next step, not this one. `uname: command not found` means `coreutils` is broken;
stop and run `./bin/preflight.sh`.

### 3. Full kernel identification

```bash
uname -a
```

Expected: one line starting with `Linux `, then the hostname, then the same release string
`uname -r` printed, then a build id like `#1 SMP PREEMPT_DYNAMIC`, a build date, then
`x86_64 GNU/Linux`.

What can go wrong: an architecture other than `x86_64` (for example `aarch64`) is fine — write
it down as-is. If the build date is older than your last kernel update, your running kernel is
not the one on disk; that matters later in lab 04.

### 4. CPU details

```bash
lscpu
```

Expected: a block of `Key: value` lines. The lines this lab uses are `Model name:`,
`CPU(s):`, `Thread(s) per core:`, `Core(s) per socket:`, `CPU max MHz:`. On the machine this
lab was written on: `Model name: Intel(R) Core(TM) i7-8650U CPU @ 1.90GHz`, `CPU(s): 8`,
`CPU max MHz: 4200.0000`.

What can go wrong: in a virtual machine `Model name` may say `QEMU Virtual CPU version 2.5+`
or similar — still hardware-visible, write it down. If `lscpu` prints nothing at all, check
`command -v lscpu` (`util-linux`).

### 5. Logical CPU count

```bash
nproc
```

Expected: a single integer — the number of logical CPUs the scheduler can use. It must equal
the `CPU(s):` line from `lscpu` (8 on the machine this lab was written on).

What can go wrong: if `nproc` prints a smaller number than `lscpu`, you are inside a
restricted cgroup or a taskset mask; run `nproc --all` and note the difference.

### 6. Memory, firmware view

```bash
lsmem --summary
```

Expected: `Memory block size:`, `Total online memory:`, `Total offline memory:` — for example
`Total online memory: 15.9G`. Exit status `0`.

What can go wrong: some kernels print `This system does not support memory blocks and
lsmem output is not available`. That is not an error in your setup: record that exact line in
the sheet and use `grep MemTotal /proc/meminfo` for both rows.

### 7. Memory, kernel view

```bash
grep MemTotal /proc/meminfo
```

Expected: exactly one line matching `MemTotal:       16098200 kB` — the number is in **kB**
and it is always **smaller** than the `Total online memory` from `lsmem`.

What can go wrong: no output means `/proc` is not mounted (`mount | grep ' /proc '`), which
would break most of this course. A number in the millions of kB is normal; a number that
looks like bytes rather than kB means you are reading a different file.

### 8. Logical CPUs, kernel view

```bash
grep -c ^processor /proc/cpuinfo
```

Expected: a single integer equal to `nproc` and to `lscpu`'s `CPU(s):` line (8 here). Each
`processor` block in `/proc/cpuinfo` is one logical CPU.

What can go wrong: a count of `0` means the pattern did not match — check that you typed
`^processor` with the caret. A count double the `Core(s) per socket` is correct, not a bug:
that is SMT/Hyper-Threading (2 threads per core).

### 9. Current CPU frequency, kernel-computed

```bash
grep -m1 'cpu MHz' /proc/cpuinfo
```

Expected: one line like `cpu MHz		: 4155.761` (note the tabs). Run this command **twice**;
the number usually changes and is never higher than `CPU max MHz` from `lscpu`.

What can go wrong: `cpu MHz` can be absent on some ARM kernels — if `lscpu` also has no
`CPU max MHz`, write "not reported by this kernel" in both cells and explain that instead.

## Observe

Put the eight values in `/tmp/linux-security-lab/01-01-inventory/inventory-sheet.md`, then
compare:

- `uname -r` and the third word of `/proc/version` are the same string. Both come from the
  kernel itself.
- `lscpu`'s `Model name` is read from the CPU with the CPUID instruction; the kernel only
  relays it. `CPU max MHz` likewise comes from firmware tables.
- `cpu MHz` is computed by the kernel from hardware counters right now. That is why it moves
  between two runs while `CPU max MHz` does not.
- `MemTotal` is smaller than `lsmem`'s `Total online memory` because the kernel keeps part of
  RAM for itself (page tables, slab, reserved regions). The difference is not a bug and not
  free RAM.

## Explain it back

Write these in `notes.md` in your own words:

1. Which two rows of the sheet are hardware values, and which two are kernel-reported?
2. Why is `MemTotal` lower than the memory the firmware reports?
3. Why does `cpu MHz` change between two identical commands but `CPU max MHz` does not?

## What breaks if I change this?

Predict first, then check if you like — none of these change the system:

- `nproc` reports the CPUs *available to your process*. What would `taskset -c 0 nproc`
  report, and why does `nproc --all` disagree? (`taskset` is read-only here.)
- If you booted a kernel with `mem=4G` on the kernel command line, which sheet rows would
  change and which would not?
- If you compared two machines with the same CPU but different kernels, which rows could
  differ? Which could not?

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/01-01-inventory`. Copy anything you want to keep
into `notes.md` first — the sheet is deleted.
