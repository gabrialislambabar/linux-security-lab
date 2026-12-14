# CHECK — Lab 03

| umask | File mode | Directory mode | Derivation |
|---|---|---|---|
| 022 | 644 | 755 | `666-022`, `777-022` |
| 077 | 600 | 700 | `666-077`, `777-077` |
| 027 | 640 | 750 | `666-027`, `777-027` |
| 000 | 666 | 777 | no bits removed |

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Exit `0`, `predictions.md` exists | Re-run from the lab directory as your user |
| 2 | Current umask | Four octal digits, usually `0022` | A different value is fine; record it |
| 3 | 022 block | `644 f-022`, `755 d-022` | `666`/`777` means the umask was not applied in that subshell |
| 4 | 077 block | `600 f-077`, `700 d-077` | `644`/`755` means you used 022 by mistake |
| 5 | 027 block | `640 f-027`, `750 d-027` | `650` is a subtraction error: group `7-2=5` |
| 6 | 000 block | `666 f-000`, `777 d-000` | Anything else means a parent umask leaked in |
| 7 | Explanation | You state files start at `666` because execute is not implied | "Because Linux" is not a pass |
| 8 | Private-key umask | You choose `077` (or `077`-equivalent) and say why | `022` leaves keys group/world-readable |
| 9 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: `mode = base & ~umask`; files base `666`, directories base `777`;
umask is inherited by child processes and applies at creation; existing files are
unaffected; and an explicit `chmod`/mode in a program can override the default.
