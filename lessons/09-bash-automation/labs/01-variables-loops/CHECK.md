# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `Lab directory:` line from `./setup.sh` | exactly `/tmp/linux-security-lab/09-01-variables-loops` | setup failed; read the `ERROR:` line |
| 2 | `ls -1 data \| wc -l` | `3` | the setup files are missing or you added your own; re-run `./setup.sh` |
| 3 | `ls -1 data` contains a name with spaces | yes: `notes with space.txt` | if it is `notes_with_space.txt` the quoting lesson is not testable |
| 4 | `./greet.sh Ada` line count | `2` lines: greeting + `  line 1 of 1` | a single line means the loop lost its first iteration |
| 5 | `./greet.sh Ada` first line | `Hello, Ada. Today is <YYYY-MM-DD>.` (date matches `date +%F`) | `Hello, .` means `$1` was never read |
| 6 | `./greet.sh Ada 3` output | 4 lines, last line exactly `  line 3 of 3` (two leading spaces) | `line 1 of 1` repeated means `repeat` defaults to 1 |
| 7 | `./greet.sh` with no argument | `usage: <full path>/greet.sh NAME [COUNT]` on stderr, no greeting on stdout | a greeting means the `[[ -z "$name" ]]` test is gone |
| 8 | Exit code of `./greet.sh` with no argument (`echo $?`) | `2` | `1` means the wrong failure class; `0` means nothing was checked |
| 9 | `./list-data.sh` last line | `total=3` | `total=5` means `$f` was unquoted in the loop body |
| 10 | `./list-data.sh` line 3 | `file 3: notes with space.txt` | `file 3: notes` means the space split the name |
| 11 | Unquoted loop `for f in data/*; do printf '%s\n' $f; done` | `5` lines | `3` lines means you typed `"$f"` by reflex — good reflex, wrong step |
| 12 | Quoted loop `for f in data/*; do printf '%s\n' "$f"; done` | `3` lines, one containing `notes with space.txt` | `5` lines means the quotes are missing |
| 13 | `bash -n greet.sh` | no output, exit code `0` | any `syntax error` line means the file was edited and left unbalanced |
| 14 | `stat -c %a greet.sh` | `755` | `644` means it cannot be run as `./greet.sh` |
| 15 | ShellCheck step | a path, or exactly `shellcheck not installed — optional, skip this step` | a `bash: shellcheck: command not found` trace means the `command -v` guard was dropped |

## Explain-it-back rubric

- Award yourself a pass only if you mention: word splitting on unquoted expansion,
  quoting to keep one value as one word, `$(...)` as command substitution captured into
  a variable, `if`/`while` as the branch/loop machinery, and `exit 2` as the "you called
  me wrong" code distinct from `1`.
