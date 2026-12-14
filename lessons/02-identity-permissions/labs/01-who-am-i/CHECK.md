# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup exit status | `0`; first line `Lab directory: /tmp/linux-security-lab/02-01-who-am-i` | Non-zero: you are root or ran from the wrong directory |
| 2 | `id` has all four parts | `uid=`, `gid=`, `groups=`, and your name in parentheses | `cannot find name` means the numeric ID has no passwd entry — record numbers |
| 3 | UID matches the number | `id -u` equals the number after `uid=` | A mismatch means you are in a namespace; note it |
| 4 | Primary group is in the group list | The GID after `gid=` appears in `id -G` | Missing means an inconsistent group database; do not edit it |
| 5 | Supplementary groups identified | `answers.md` names at least one group from `id -G` beyond the primary, or says "none" | A copied list without names is not a pass |
| 6 | `wheel` answered | You state whether you are a member, from `getent group wheel` or `id -G` | Do not assume `sudo` works because the group exists |
| 7 | Namespace (or skip) | Inside `unshare -Ur`: `uid=0`; outside: your real UID; or a clear "restricted on this kernel" note | `uid=0` outside the namespace is impossible; re-read the command |
| 8 | Cleanup | Cleanup prints `Removed /tmp/linux-security-lab/02-01-who-am-i` and the path is gone | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass must mention: the kernel checks numeric UIDs/GIDs, not names; the **effective**
UID is used for access checks; supplementary groups are additional GIDs checked after
the primary group; and `wheel` is a policy group, not a magic root switch.
