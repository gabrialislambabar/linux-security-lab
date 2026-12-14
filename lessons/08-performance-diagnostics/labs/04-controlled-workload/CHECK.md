# CHECK — Lab 04

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Exit `0`, lab directory printed | No user manager: use a desktop login |
| 2 | Unit started | `Running as unit: lab-limited.service` | Access denied: a property was refused; record it |
| 3 | CPU quota | `CPUQuotaPerSecUSec=500ms` (or `500000` on older systemd) | `infinity`: quota not applied |
| 4 | Memory max | `MemoryMax=268435456` | A different value: typo or property refused |
| 5 | Scoped burn | Runs ~8 s, CPU time well under 8 s | CPU time ≈8 s means the quota did not apply |
| 6 | Bottleneck evidence | Two numbers cited (wall time + CPU usage, or memory current + max) | A single number is not a diagnosis |
| 7 | Quota meaning | 50% of one core, not 50% of the machine | "50% of all CPUs" fails the outcome |
| 8 | Stop | `lab-limited` inactive | A running unit means cleanup was skipped |
| 9 | Cleanup | No `lab-limited` unit, lab dir gone | Leftover unit is a real change |

## Explain-it-back rubric

A pass mentions: cgroup limits are kernel-enforced; `CPUQuota` is per-core; `MemoryMax`
limits the group's memory and causes reclaim/failure; measurements come from systemd
or the process, not from the request; and naming a bottleneck requires two numbers.
