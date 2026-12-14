# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | `burn.sh` exists, exit `0` | Re-run as your normal user |
| 2 | Idle load | Three numbers from `/proc/loadavg` | Do not read them as percentages |
| 3 | Idle CPU | `vmstat` shows high `id`, low `r`/`b` | Command missing: use `top` |
| 4 | Burners | Two jobs start and stop within 15 s | They exit early: rerun steps 4–5 together |
| 5 | Under load | `r` around 2, `id` lower, load 1-min rises | `r` stays 0: burners already finished |
| 6 | Load vs CPU | You state load counts runnable **and** blocked tasks | "Load is CPU %" fails the outcome |
| 7 | Machine capacity | You compare load to `nproc`, not to 100 | Missing this makes the numbers meaningless |
| 8 | Cleanup | No burner runs; directory removed | A leftover burner is a safety/cleanup failure |

## Explain-it-back rubric

A pass mentions: load average is a task count over 1/5/15 minutes; it includes
uninterruptible I/O wait; CPU utilization is a time percentage; and "too much load"
means compared with the number of CPUs (`nproc`), not against 100.
