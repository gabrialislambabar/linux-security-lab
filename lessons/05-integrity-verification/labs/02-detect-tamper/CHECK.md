# CHECK — Lab 02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Two identical files, exit `0` | Re-run from the lab directory |
| 2 | Baseline | One line in `baseline.sha256` | Empty file: wrong directory |
| 3 | Byte replace | No output; file length unchanged | Size changed: you used `>`/`>>` or omitted `conv=notrunc` |
| 4 | mtime restore | `stat` shows identical `%s` and `%y` for both files | Different mtime: re-run `touch -r` |
| 5 | Hash check | `message.txt: FAILED`, exit `1` | `OK` means `dd` did not modify the file |
| 6 | `cmp -l` | Exactly one differing byte, position 1 | More lines means you changed more than one byte |
| 7 | Explanation | Metadata can be preserved; only content hashing sees the edit | "stat is unreliable" without the byte reason is incomplete |
| 8 | Manifest attack | You say to sign the manifest or keep it off-system | Missing this fails the outcome |
| 9 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: `dd conv=notrunc` replaces in place; `touch -r` copies timestamps;
size/mtime are metadata and can be forged; a hash covers content; and an attacker who
can edit both file and baseline defeats an unsigned baseline.
