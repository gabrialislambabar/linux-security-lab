# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Sheet exists, exit `0` | Re-run as your normal user |
| 2 | `capsh --print` | A `Bounding set:` line and a `Current:` line | Missing command: libcap absent; use `/proc/self/status` |
| 3 | Four masks | `CapInh`, `CapPrm`, `CapEff`, `CapBnd` in `/proc/self/status` | Fewer lines: wrong process or kernel; re-run in your shell |
| 4 | CapEff for UID 1000 | Usually all zeros | Non-zero: you are root or in a privileged container; record it |
| 5 | Decode | `capsh --decode` produces names, or an empty set for zero | Wrong digit count explains odd output |
| 6 | File caps | A list or "none"; you record at least one entry or state none | Do not invent entries |
| 7 | Port 80 answer | `CAP_NET_BIND_SERVICE` | `CAP_SYS_ADMIN` is over-broad |
| 8 | Bounding set | You say it caps what can ever be gained | "It is just a limit" is incomplete |
| 9 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: permitted vs effective, the bounding set as an upper limit, file
capabilities attaching to executables, and `CAP_NET_BIND_SERVICE` as the narrow power
for low ports.
