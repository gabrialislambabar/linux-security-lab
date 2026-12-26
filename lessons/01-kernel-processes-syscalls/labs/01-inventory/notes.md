# Lab 01 — Inventory notes

## Inventory sheet

| # | What | Command | Observed value |
| --- | --- | --- | --- |
| 1 | Kernel release | `uname -r` | `7.3.6-17-omarchy` |
| 2 | Full kernel identification | `uname -a` | `Linux gabrial 7.3.6-17-omarchy #1 SMP PREEMPT_DYNAMIC Wed, 09 Dec 2026 04:34:39 +0000 x86_64 GNU/Linux` |
| 3 | CPU model (hardware) | `lscpu` → `Model name:` | `Intel(R) Core(TM) i7-8650U CPU @ 1.90GHz` |
| 4 | Logical CPUs | `nproc` | `8` |
| 5 | MemTotal (kernel-reported) | `grep MemTotal /proc/meminfo` | `MemTotal:       16098200 kB` |
| 6 | Online memory (firmware view) | `lsmem --summary` | `Total online memory: 15.9G` |
| 7 | CPU max MHz (hardware/firmware) | `lscpu` → `CPU max MHz:` | `4200.0000` |
| 8 | CPU current MHz (kernel-computed) | `grep -m1 'cpu MHz' /proc/cpuinfo` | `3430.761` (varied: `3430.761`, `708.917`, `800.030`) |

`lsmem --summary` also reported `Total offline memory: 0B` and memory block size `128M`.

## Predict

### 1. Will `uname -r` and the `Model name` in `lscpu` change if you reboot? Which one changes when you update the kernel package?

`uname -r` will not change on reboot because it is the release version of the running kernel.
The model name will not change on reboot either. A kernel package update changes the kernel
release version.

### 2. Is `MemTotal` in `/proc/meminfo` equal to the RAM you bought? If not, is it bigger or smaller, and why?

`MemTotal` is **smaller** than the firmware RAM total: it reports usable RAM (~15.3 GiB)
while the firmware reports 15.9G online, because the kernel reserves memory for itself.

### 3. `lscpu` prints `CPU max MHz`; `/proc/cpuinfo` prints `cpu MHz`. Which one will be the same after you run it twice, and which one will move?

| Command | 1st run | 2nd run | Result |
| --- | --- | --- | --- |
| `lscpu` → `CPU max MHz` | `4200.0000` | `4200.0000` | stays the same |
| `grep -m1 'cpu MHz' /proc/cpuinfo` | `3238.312` | `3197.444` | moves |

`cpu MHz` changes because of dynamic CPU frequency scaling. The kernel and CPU adjust the
clock speed every few milliseconds based on:

- **Workload** — lowers speed when idle, boosts it when work is needed.
- **Temperature and power limits** — Intel Turbo Boost / AMD Precision Boost change the
  frequency based on heat and active cores.

Each read is a live snapshot of core 0's current speed.

## Explain it back

### 1. Which two rows of the sheet are hardware values, and which two are kernel-reported?

Row 1 and Row 2, 5, 8 are kernel-reported. Row 3, 4, 6, 7 are hardware-reported.

### 2. Why is `MemTotal` lower than the memory the firmware reports?

`MemTotal` is the kernel-reported total usable RAM installed. The firmware reports the whole
RAM (online or offline combined), whether it is available or not, so firmware reports more
memory than `MemTotal`.

### 3. Why does `cpu MHz` change between two identical commands but `CPU max MHz` does not?

`cpu MHz` changes because it is the actual recorded clock speed at that moment, influenced
by workload, power limits, and temperature. `CPU max MHz` does not change because it is the
maximum limit of the CPU core.

## What breaks if I change this?

### 1. What would `taskset -c 0 nproc` report, and why does `nproc --all` disagree?

`nproc` reports the CPUs available to the current process. `taskset -c 0 nproc` gave `1`,
because affinity restricts the process to CPU 0. `nproc --all` gave `8`, because `--all`
ignores affinity/quotas and counts all installed processors. I first guessed `taskset` gives
the first core's info.

### 2. If you booted with `mem=4G`, which sheet rows change?

`mem=4G` limits the kernel to about 4 GiB of RAM. Rows **5** (`MemTotal`) and **6** (online
memory) change; the other rows do not.

### 3. Same CPU, different kernels: which rows could differ?

Rows 1 and 2 (kernel release/identification) and the kernel-reported CPU rows could differ.
Hardware/firmware rows could not.

## Command reference

### `uname`

Prints system information; used for kernel version, OS, and CPU architecture.

| Flag | Prints |
| --- | --- |
| `-s` (default) | kernel name |
| `-r` | kernel release |
| `-a` | all information (except `-p`/`-i` if unknown) |
| `-v` | kernel version |
| `-m` | machine hardware name |
| `-n` | network node hostname |
| `-p` | processor type (non-portable) |
| `-i` | hardware platform (non-portable) |
| `-o` | operating system |

### `lscpu`

Displays CPU architecture information. Useful output keys:

| Key | Meaning |
| --- | --- |
| `Model name:` | CPU model (from CPUID/hardware) |
| `CPU(s):` | logical CPUs |
| `Thread(s) per core:` | SMT/Hyper-Threading threads per core |
| `Core(s) per socket:` | physical cores |
| `CPU max MHz:` | maximum frequency (firmware/hardware) |

Use `lscpu --help` for the full option list.

### `nproc`

Prints the number of processing units available to the current process.

| Flag | Meaning |
| --- | --- |
| `--all` | count installed processors, ignoring OpenMP variables and CPU quotas |
| `--ignore=N` | exclude N processing units if possible; minimum result is 1 |

- **`--ignore=N`:** `N` is an integer. `nproc --ignore=2` on a 4-CPU system prints `2`;
  `--ignore=10` stops at `1`, never `0` or negative.
- **Available to the current process:** `nproc` refers to the process running it, so it can
  be smaller than total CPUs inside a cgroup/container, under `taskset`, or under
  `OMP_THREAD_LIMIT`.
- **Online vs offline processors:** an online processor is used by the kernel; an offline
  processor exists physically but is disabled. `nproc` counts online processors available to
  the process; `nproc --all` counts all installed processors.
- **OpenMP variables:** `OMP_NUM_THREADS` sets the minimum count `nproc` prints;
  `OMP_THREAD_LIMIT` sets the maximum. Example: `OMP_THREAD_LIMIT=2 nproc` prints `2`, while
  `nproc --all` still prints `8` on an 8-CPU machine.

### `lsmem`

Lists memory ranges and their online status.

- `-a` / `--all`: list every memory block.
- `-o` / `--output`: choose columns.
- `--summary`: print summary totals (`never`, `always`, `only`).
- Key columns: `RANGE`, `SIZE`, `STATE`, `REMOVABLE`, `BLOCK`, `NODE`, `ZONES`.

**Online memory** is physical RAM the kernel is actively using and can allocate now.
**Offline memory** exists physically but is disabled until brought online. The **firmware
view** (BIOS/UEFI/ACPI or hypervisor) reports the physical memory layout; `/proc/meminfo` and
`free -h` show the kernel's usage view instead. This matters for memory hotplugging on
VMs/servers and for NUMA/zone troubleshooting.

### `/proc/meminfo`

A virtual file generated live by the kernel; it reports real-time memory and swap statistics.

| Line | Meaning |
| --- | --- |
| `MemTotal:` | total usable RAM installed |
| `MemFree:` | completely unused RAM |
| `MemAvailable:` | RAM available for new programs (includes reclaimable cache/buffers) |
| `Buffers` / `Cached` | RAM used by kernel disk caching |
| `SwapTotal` / `SwapFree` | total and unused swap |

Useful for exact memory checks, diagnosing slowdowns/memory leaks/OOM, and as the source that
`free`, `top`, and `htop` read.

### `/proc/cpuinfo` and `grep -m1`

`/proc/cpuinfo` is a virtual file listing details per CPU core/thread:

| Field | Meaning |
| --- | --- |
| `processor` | core/thread number (0, 1, 2, ...) |
| `model name` | exact CPU model |
| `cpu MHz` | current clock speed |
| `cache size` | L2/L3 cache size |
| `flags` | CPU features (virtualization, encryption, etc.) |

`-m1` (`--max-count=1`) makes `grep` stop after the first matching line, because
`/proc/cpuinfo` repeats a full block for every core. Without `-m1`, `grep` prints `cpu MHz`
for every core.
