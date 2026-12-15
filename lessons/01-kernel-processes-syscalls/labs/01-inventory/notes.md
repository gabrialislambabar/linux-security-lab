
# Inventory sheet — Lab 01

Fill in every "your value" cell with the exact string the command printed.
Do not round, reformat, or convert units.

| # | What | Command | Your value |
|---|---|---|---|
| 1 | Kernel release | `uname -r` |7.3.6-17-omarchy |
| 2 | Full kernel identification | `uname -a` | Linux gabrial 7.3.6-17-omarchy #1 SMP PREEMPT_DYNAMIC Wed, 09 Dec 2026 04:34:39 +0000 x86_64 GNU/Linux |
| 3 | CPU model (from the hardware) | `lscpu`, line `Model name:` |   Model name:                Intel(R) Core(TM) i7-8650U CPU @ 1.90GHz |
| 4 | Logical CPUs | `nproc` | 8 |
| 5 | MemTotal (kernel-reported) | `grep MemTotal /proc/meminfo` | MemTotal:       16098200 kB |
| 6 | Online memory (firmware view) | `lsmem --summary` | Memory block size: 128M, Total online memory: 15.9G ,Total offline memory: 0B, Memmap on memory parameter: no |
| 7 | CPU max MHz (hardware/firmware) | `lscpu`, line `CPU max MHz:` | CPU max MHz:             4200.0000, CPU max MHz:             4200.0000 |
| 8 | CPU current MHz (kernel-computed) | `grep -m1 'cpu MHz' /proc/cpuinfo` | cpu MHz		: 3430.761, cpu MHz		: 708.917, cpu MHz		: 800.030 |

Rows 7 and 8 are a pair: the same CPU frequency, one value from the hardware and one
computed by the kernel. Put both numbers next to each other and write one sentence
explaining why they are different.
