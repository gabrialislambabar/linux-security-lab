# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `wc -l < events.log` | `12` | `11` means the fixture lost its trailing newline; re-run `./setup.sh` |
| 2 | `wc -l < report.txt` | `8` | more means something extra was appended; fewer means one `>>` was a `>` |
| 3 | Line 1 of `report.txt` | matches `^Report generated [0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$` | a literal `%F` means `date` was not given a `+` format |
| 4 | Line 2 of `report.txt` | exactly `total=12` | `total=12 events.log` means `<` was dropped inside `$(...)` |
| 5 | Line 3 of `report.txt` | exactly `denied=4` | `denied=3` or `denied=5` means the pattern matched the wrong status |
| 6 | Line 4 of `report.txt` | exactly `ok=8` | `ok=0` means the `$(...)` never ran, usually single quotes |
| 7 | Line 5 of `report.txt` | exactly `denied-by-user:` | a literal `\n` means `echo` was used instead of `printf` |
| 8 | Line 6 of `report.txt` | exactly `2 alice` (no leading spaces) | `      2 alice` means the `awk` stage is missing |
| 9 | Lines 7 and 8 of `report.txt` | exactly `1 carol` then `1 bob`, in that order | reversed order means `sort -rn` became plain `sort -n`; `1 bob` before `1 carol` is the same bug |
| 10 | `./verify-report.sh` | eight `ok:` lines, then `PASS: format`, exit code `0` | each `FAIL:` line names one wrong field; fix only that field |
| 11 | `cat -n scratch.txt` | 2 numbered lines: `first`, `second` | 1 line means `>>` was typed as `>` |
| 12 | `wc -l < errors.txt` | `1` | `0` means stderr went to the terminal, i.e. `>>` instead of `2>>` |
| 13 | `grep -c 'status=denied' events.log` | `4` (and exit code `0`) | exit code `1` means zero matches |
| 14 | Files left in the lab directory | `events.log`, `verify-report.sh`, `report.txt`, `scratch.txt`, `errors.txt` — 5 entries | a missing `report.txt` means step 4 never ran; `verify-report.sh` would say `FAIL: ... not found` |

## Explain-it-back rubric

- Award yourself a pass only if you mention: `>` truncates while `>>` appends, `2>>`
  redirects only the error stream, `|` passes stdout of one command into the next, `tee`
  writes to a file *and* the screen (with `-a` appending), and `grep -c` returning exit
  code `1` when the count is zero.
