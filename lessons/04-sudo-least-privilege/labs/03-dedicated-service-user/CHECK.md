# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | `svc-lab` exists with `/usr/sbin/nologin`; lab path printed | Run inside the container |
| 2 | Process owner | `ps -o user= -C python3` shows `svc-lab` | `root` means the launch forgot `runuser` |
| 3 | Listener | `ss -tlnp` shows `127.0.0.1:8081` owned by that python3 PID | No line: the process exited; read its output |
| 4 | File access | `runuser -u svc-lab -- cat service-data.txt` succeeds | `Permission denied`: owner/mode reset |
| 5 | Least privilege stated | You say the service did not need root for a high port or its own file | "It is safer" without specifics is not a pass |
| 6 | Port 80 question | You name `CAP_NET_BIND_SERVICE` (or a socket unit) | "Run as root" is the wrong answer |
| 7 | Cleanup | `pkill -u svc-lab` leaves no process; path removed | A surviving process means cleanup was skipped |

## Explain-it-back rubric

A pass mentions: a service user has no login shell and owns only the service's files;
the process runs with that UID, so kernel checks apply to it; a high port needs no
privilege; and binding a low port needs one capability or a socket unit, not full
root.
