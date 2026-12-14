# CHECK — Lab 04

| Path | Special bit | Octal | Meaning |
|---|---|---|---|
| `setuid-demo` | setuid | 4755 | runs with the file owner's UID |
| `setgid-demo` | setgid | 2755 | runs with the file's group |
| `shared-drop` | sticky | 1777 | only the file owner may delete/rename in a world-writable dir |
| `team-dir` | setgid | 2775 | new entries inherit the directory's group |
| `team-dir/before.txt` | none | 664 | ordinary file |

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Four fixtures plus `classify.md`, exit `0` | Re-run as your normal user |
| 2 | `setuid-demo` | `-rwsr-xr-x`, `4755` | `-rwxr-xr-x 755` means the setuid bit was lost |
| 3 | `setgid-demo` | `-rwxr-sr-x`, `2755` | Capital `S` means setgid without group execute; not this fixture |
| 4 | `shared-drop` | `drwxrwxrwt`, `1777` | `777` means sticky is missing |
| 5 | `team-dir` | `drwxrwsr-x`, `2775` | `775` means setgid is missing |
| 6 | `find -perm /6000` | The two binaries plus `team-dir` | A missing `team-dir` means its setgid bit is gone |
| 7 | New file inherits group | `after.txt` group equals `team-dir` group | Same group for another reason (single user) — explain the mechanism |
| 8 | Script setuid | You state it is ignored for `#!` scripts | "It works" is wrong for Linux |
| 9 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass distinguishes all three bits, names the octal position, explains setgid's two
different meanings (file vs directory), and explains that setuid on a script is not
honoured by the kernel.
