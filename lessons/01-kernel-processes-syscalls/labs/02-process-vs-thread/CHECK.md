# CHECK — Lab 02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `./setup.sh` | exit `0`; first line `Lab directory: /tmp/linux-security-lab/01-02-process-vs-thread`; `test -x` passes on `start.sh` | Missing files: re-run setup (it wipes and recreates). `run this as your normal user` means you are root |
| 2 | `bash .../start.sh` | exactly one line `started pid <digits>`, exit `0`; `threads.pid` matches `^[0-9]+$` | Exit `3` = no `python3`; use the fallback section in `steps.md` |
| 3 | `echo "$P"` | one integer, and `test -d /proc/$P` exits `0` | Empty: re-run `P=$(cat .../threads.pid)`. Process gone: restart from step 2 |
| 4 | `ps -Lf -p "$P"` | header + **5** rows; `PID` identical in all 5; `LWP` all different; `NLWP` = `5` | 1 row = single-threaded fallback ran; >5 = a stale copy is still running, run `./cleanup.sh` |
| 5 | `ps -o pid,ppid,nlwp,comm -p "$P"` | one data row with `NLWP` = `5` and `COMMAND` = `python3` | `NLWP` = 1 means `$P` is not the four-thread process |
| 6 | `pstree -p "$P"` | `python3(<pid>)` plus four `{python3}(<tid>)` entries enclosed in `{}` | No braces: this `pstree` build hides threads — rows 7 and 8 still prove the point |
| 7 | `ls /proc/$P/task` | exactly **5** numeric names, and one of them equals `$P` | 1 name = threads never started; `No such file` = process already exited |
| 8 | `grep -H -E '^(Tgid|Pid):' /proc/$P/task/*/status` | 10 lines; all five `Tgid:` equal `$P`; the five `Pid:` values are all different | Differing `Tgid` = you are looking at several processes, not one |
| 9 | `sha256sum /proc/$P/task/*/maps` | 5 lines, **5 identical hashes**, 5 different paths | Different hashes = separate address spaces (processes, not threads) |
| 10 | `kill "$P"` then `ps -p "$P"` | `kill` exit `0`, no output; `ps` prints only the header and exits `1` | Still listed: the process is alive, repeat `kill "$P"` |
| 11 | `notes.md` recorded | the PID, the four TIDs, `NLWP` = 5, and the one-sentence thread-vs-process explanation | A list of commands with no numbers is not a pass |
| 12 | Cleanup | `Stopped process <digits>` (or `Nothing to remove` when already stopped) then `Removed /tmp/linux-security-lab/01-02-process-vs-thread`; `test -e` the path exits `1` | Leftover directory: cleanup was not run |

## Explain-it-back rubric

- Award yourself a pass only if you mention: **one PID / one address space** shared by all
  threads; **one TID (LWP) per thread**, which is what the scheduler switches between; that
  `pstree`'s `{braces}` denote threads rather than child processes; and that `kill` on the PID
  terminates the whole thread group at once.
- Also required: two concrete numbers from your own run (your PID and one TID, or `NLWP` = 5)
  and a statement of what a *process* would look like instead (separate PIDs, separate
  `/maps`).
