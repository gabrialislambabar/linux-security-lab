# CHECK — Lab 02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | `allocate.py` exists, exit `0` | Re-run from the lab directory |
| 2 | Baseline | `free -h` shows all seven columns | Missing `available`: very old procps |
| 3 | Counters | Six `/proc/meminfo` lines recorded | Use the exact units (kB) |
| 4 | Allocation | `pid ... allocated 100 MiB` | MemoryError: machine already pressured; stop |
| 5 | During | `available` drops by roughly 100 MiB; `used` rises | No change: process already exited |
| 6 | After | `available` recovers; `buff/cache` may stay high | `free` staying small is normal |
| 7 | Explanation | `available` includes reclaimable cache; `free` does not | "Free RAM is wasted RAM" without the reclaim point is incomplete |
| 8 | Swap | You say swap is a pressure symptom, not extra RAM | Confusing swap with free memory fails the outcome |
| 9 | Cleanup | Directory removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: page cache uses otherwise-idle RAM and is reclaimable; `available`
estimates memory a new workload can use; `free` is only untouched RAM; swap is disk
used under pressure and increases latency; and PSI (if present) shows waiting, not
capacity.
