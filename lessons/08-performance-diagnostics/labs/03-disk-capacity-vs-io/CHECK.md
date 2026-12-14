# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Lab directory printed, exit `0` | Re-run as your normal user |
| 2 | Capacity before | `df -h /tmp` line with Avail/Use% recorded | Do not skip this baseline |
| 3 | I/O before | `vmstat` `bi`/`bo` near 0, `wa` low | Busy system: note it and use the delta |
| 4 | Write | 200 MiB `big.bin`, no error | `No space left`: reduce count and say so |
| 5 | During | `bo` rises; `wa`/PSI `some` may rise | `dd` already finished: rerun steps 4–5 together |
| 6 | Capacity after | Used up ~200 MiB, Avail down | No change means the file was not created |
| 7 | Distinction | You say capacity ≠ throughput/saturation | "df says 40%, so it is fine" fails the outcome |
| 8 | Cleanup | `big.bin` gone, space returned | A leftover 200 MiB file is a cleanup failure |

## Explain-it-back rubric

A pass mentions: `df` measures space; `vmstat` `bo`/`bi` and PSI measure activity and
waiting; `wa` is a CPU-time hint that can have other causes; and a device can be
saturated while mostly empty.
