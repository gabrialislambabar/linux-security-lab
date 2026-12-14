# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Directory printed, exit `0` | Re-run as your normal user |
| 2 | Original net inode | A `net:[...]` value | No output: `/proc` problem |
| 3 | New net inode | Different inode inside `unshare -Urn` | `Operation not permitted`: you used `-n` without `-U` |
| 4 | Interfaces | Only `lo` inside | `eth0` present means you are still in the host net ns |
| 5 | UTS | Hostname changes only inside `unshare -u` | Host name changed outside: you did not use a namespace |
| 6 | PID | `$$` is 1 or small; `ps` is short | Host process list means `--mount-proc` missing |
| 7 | `lsns` | A net namespace table | Command missing: util-linux |
| 8 | Explanation | Each namespace isolates a different resource | "Namespaces are containers" without specifics is incomplete |
| 9 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass names the resource for each namespace (net = interfaces/routes, UTS = hostname,
PID = process IDs, mount = mount table) and explains that a PID namespace needs a
matching `/proc` mount to be visible to tools.
