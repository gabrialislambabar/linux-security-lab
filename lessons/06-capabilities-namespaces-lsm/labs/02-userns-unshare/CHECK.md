# CHECK — Lab 02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Empty lab dir, exit `0` | Re-run as your normal user |
| 2 | Host UID | `id -u` prints your real UID (e.g. 1000) | `0` means you are root; use your account |
| 3 | Inside ID | `unshare -Ur ... id` shows `uid=0(root)` | `Operation not permitted`: use the container, do not change sysctls |
| 4 | Inside file | `stat` inside shows `0:0` | A different number means the touch failed or you used a path outside the shared dir |
| 5 | Outside file | `stat` outside shows your real UID:GID | `0:0` outside means real root created it |
| 6 | `uid_map` | `0 <your-uid> 1` | Shape differs: read `man user_namespaces` §uid_map |
| 7 | Explanation | UID 0 is a mapping, not host root | "I am root" is wrong and unsafe |
| 8 | Host file question | You say the mapped outside UID still decides host access | Missing this fails the outcome |
| 9 | Cleanup | Path and `inside` removed | Leftover file means cleanup was skipped |

## Explain-it-back rubric

A pass mentions: `uid_map` maps 0 inside to the real UID outside; host permission
checks use the outside UID; namespaces isolate views, not ownership; and `-r` writes
the mapping for you.
