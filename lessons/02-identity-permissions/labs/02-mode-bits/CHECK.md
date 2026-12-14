# CHECK — Lab 02

Pass = every row of your predicted matrix matches the observed table, and you can
explain the mismatches. The probe prints `1` for allowed and `0` for denied.

| Case | Mode | Alice (owner) r w x | Bob (devs) r w x | Carol (other) r w x |
|---|---|---|---|---|
| m1 owner-only | 640 alice:alice | 1 1 0 | 0 0 0 | 0 0 0 |
| m2 group-read | 640 alice:devs | 1 1 0 | 1 0 0 | 0 0 0 |
| m3 other-read | 644 alice:alice | 1 1 0 | 1 0 0 | 1 0 0 |
| m4 private | 600 alice:alice | 1 1 0 | 0 0 0 | 0 0 0 |
| m5 secret.txt | 640, parent 750 | 1 1 0 | 0 0 0 | 0 0 0 |
| m6 true | 711 alice:alice | 1 1 1 | 0 0 1 | 0 0 1 |

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Six fixtures, `probe.sh` executable, exit `0` | Re-run inside `sandbox.sh lab` |
| 2 | Alice's table | Matches the "Alice" column exactly | You likely applied group/other bits to the owner; the owner slot is checked first |
| 3 | Bob's table | `m2` read allowed, `m3` read allowed, `m5` denied | `m2` denied: check `id bob` / `getent group devs` |
| 4 | Carol's table | Only `m3` read and `m6` execute | `m2` allowed means Carol is in `devs`; check membership |
| 5 | `m5` explanation | You name the directory's `x` bit as the blocker | "The file is 640" is incomplete: traversal comes first |
| 6 | `m6` explanation | Execute without read: the kernel can run an already-readable binary; `test -r` is false | Do not claim `711` means read |
| 7 | Cleanup | Path removed, container exits | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: owner → group → other, first match wins; directory `x` is required
to reach a child; group checks use the file's group plus the process's
supplementary groups; and `711` grants execute but not read to "other".
