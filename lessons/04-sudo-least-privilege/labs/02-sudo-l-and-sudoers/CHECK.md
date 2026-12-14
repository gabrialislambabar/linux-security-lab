# CHECK — Lab 02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Exit `0`, alice exists, lab path printed | Run inside `sandbox.sh lab` |
| 2 | Rule created with visudo | `visudo -cf /etc/sudoers.d/90-lab` prints `parsed OK` | A syntax error means do not save; fix it in visudo |
| 3 | Allowed command | `runuser -u alice -- sudo -n /usr/bin/id` prints `uid=0(root)` and exits `0` | Password prompt/denial: check `NOPASSWD` and the exact path |
| 4 | Denied command | `whoami` prints "not allowed" and exits `1` | If it succeeds, the rule is broader than `/usr/bin/id` |
| 5 | Policy read-back | `sudo -l -U alice` shows only the intended rule | Extra entries mean another file grants them |
| 6 | Explanation | You name all four fields and why the path is exact | "Because sudoers says so" is not a pass |
| 7 | Cleanup | `/etc/sudoers.d/90-lab` is gone; lab path removed | A leftover file proves cleanup was skipped |

## Explain-it-back rubric

A pass mentions: user/host/run-as/command fields; command matching includes the
absolute path and arguments; `NOPASSWD` skips authentication for that rule; and a
narrow rule is least privilege because it cannot run a different program.
