# CHECK — Lab 02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `./assert-exit-codes.sh` output | exactly 3 lines: `missing-arg exit=2`, `missing-source exit=1`, `success exit=0` | any other number is the code the script really returns; fix the script, not the check |
| 2 | Exit code of `./copy-pair.sh` with no argument | `2` | `1` = wrong usage code; `0` = the `$# -ne 2` test is gone |
| 3 | Stderr of that run | `usage: <full path>/copy-pair.sh SRC DST`, one line | a `copied` line means arguments were accepted |
| 4 | Exit code with a missing source | `1` | `2` = it took the usage branch (wrong argument count); `0` = failure ignored |
| 5 | Stderr with a missing source | two lines: `ERROR: no such file: <path>` then `trap: removed temp file` | a missing `trap:` line means the temp file leaked |
| 6 | Exit code of the successful copy | `0` | non-zero means the `cp`/`mv` failed; read its message |
| 7 | Stdout of the successful copy | one line `copied <path>/src/input.txt to <path>/src/out.txt`; no `trap:` line | a `trap:` line on success means `trap - EXIT` is missing |
| 8 | `sha256sum src/input.txt src/out.txt` | two identical 64-character hex hashes | different hashes = truncated copy |
| 9 | `ls -1 src/` | `input.txt` and `out.txt` only — 2 lines | a `*.tmp` name means the trap leaked |
| 10 | `grep -c 'trap' copy-pair.sh` | `2` — the `trap ... EXIT` line and the `trap - EXIT` line | fewer means a trap line was deleted |
| 11 | `bash -n copy-pair.sh` | no output, exit code `0` | any `syntax error` line means unbalanced quoting in the trap |
| 12 | `stat -c %a copy-pair.sh` | `755` | `644` means `./copy-pair.sh` cannot run |

## Explain-it-back rubric

- Award yourself a pass only if you mention: `set -euo pipefail` and what each of the
  three switches stops, `exit 2` as usage versus `exit 1` as runtime failure versus `0`
  as success, `$?` as the code of the last command only, and `trap ... EXIT` / `trap -`
  as guaranteed cleanup that survives failure.
