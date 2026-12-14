# CHECK — Lab 05

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Exit `0`, `observe.md` exists | No user manager: use a desktop/user session |
| 2 | Unit started | `systemd-run` prints `Running as unit: lab-hardening.service` | Access denied on a property: remove that property, record it |
| 3 | NoNewPrivileges | `systemctl --user show ... -p NoNewPrivileges` prints `yes` | `no` means it was not applied; say so honestly |
| 4 | PrivateTmp | Prints `yes` | `no` is an accepted result if the manager refused; record it |
| 5 | User | `User=` is empty for a user unit | A non-empty `root` would be a serious misconfiguration |
| 6 | Kernel flag | The unit's `/proc/<pid>/status` shows `NoNewPrivs: 1` | `0` means the property did not take effect |
| 7 | Stop | `is-active` prints `inactive` | A running unit means cleanup was skipped |
| 8 | Explanation | You distinguish kernel flag vs mount namespace and state one concrete removal | "It is hardened" without a mechanism is not a pass |

## Explain-it-back rubric

A pass mentions: `NoNewPrivileges` is a kernel flag that blocks gaining privileges;
`PrivateTmp` is a private mount namespace for `/tmp`; a user unit already runs with
your UID so `User=` is empty; and refusing `User=root` from a user manager is
correct because it would be privilege elevation.
