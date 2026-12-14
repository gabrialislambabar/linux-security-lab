# CHECK — Lab 07-02

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Exit status of the `systemd-run` command in section 2 | `0` (`echo $?` prints `0`) | Non-zero means the job was never queued: something already owns the name `lab-fail`. |
| 2 | `systemctl --user is-active lab-fail` after the run | `failed` | `inactive` = you reset it; `active` = the shell command never exited (quoting). |
| 3 | `systemctl --user show -p ExecMainStatus --value lab-fail` | `7` | `0` means the `exit 7` did not reach `sh`; re-check the single-quoted `-c` argument. |
| 4 | `systemctl --user show -p ExecMainCode --value lab-fail` | `1` | `2` means the process died from a signal, not from `exit`. |
| 5 | `systemctl --user show -p Result --value lab-fail` | `exit-code` | `success` = the process was never seen exiting non-zero; `signal` = it was killed. |
| 6 | `journalctl --user -u lab-fail -b --no-pager` | contains the string `Main process exited, code=exited, status=7` and a line containing `Failed with result 'exit-code'` | No entries: the user journal has no data for this boot — check `journalctl --user -n 1`. |
| 7 | `journalctl --user -u lab-fail -b --no-pager -o cat \| grep -c lab-marker` | `1` or more | `0` means stdout was not captured, or you are on a different boot. |
| 8 | `journalctl --user -u lab-fail -b --no-pager \| grep -c 'lab-fail.service'` | `2` or more | `1` means you are seeing only the start line — the exit line is missing, so the unit may still be running. |
| 9 | After `systemctl --user reset-failed lab-fail`: `systemctl --user is-active lab-fail` | `inactive` | `failed` means the reset did not happen (no `--user`?). |
| 10 | Section 10 count after the reset | ≥ `1` — the journal still answers for a unit that no longer exists | `0` means you lost the evidence: you filtered by the wrong boot or rotated the journal. |

## Explain-it-back rubric

Award yourself a pass only if you mention:

- that `systemd-run` reports **"job queued"**, not "program succeeded", so the shell
  exit status and the service result are different facts;
- the concrete number `7` as the process exit status, `ExecMainCode=1` as "exited on
  its own", and `Result=exit-code` as systemd's summary;
- that the journal keeps the evidence after the unit's state is reset, and that `-b`
  restricts the search to the current boot;
- that `journalctl --user -u <unit>` is the narrow query and `-p err` is the wide
  one, and why you start narrow when you already know the unit name;
- one thing a service log will **not** tell you (for example: why the program chose
  to exit — the journal has evidence, not intent).
