# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Exit `0`, `policy-sheet.md` exists | Re-run as your normal user |
| 2 | `sudo -l` ran | A "may run the following commands" block, or an explicit denial | A denial is a valid result; record it and use the container |
| 3 | Sheet row complete | Run-as user, password requirement, command list | "ALL" without explaining what it covers is incomplete |
| 4 | Riskiest entry named | The broadest command/user combination, with a reason | Picking the first line is not a reason |
| 5 | NOPASSWD identified | You say what it removes and what that enables | "It is faster" is not a risk analysis |
| 6 | sudo vs root | You state that `sudo command` is per-command and audited, `sudo -i` is a root shell | Confusing the two fails the outcome |
| 7 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: sudo consults `/etc/sudoers`/`sudoers.d`, runs exactly one command
as the target user, logs the command; `NOPASSWD` removes authentication, so any
process running as that user can use the rule; `sudo -i` gives a persistent root
shell; and a narrow rule names an absolute path and exact arguments.
