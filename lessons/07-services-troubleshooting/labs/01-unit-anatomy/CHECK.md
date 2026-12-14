# CHECK — Lab 07-01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `systemctl --user is-active lab-anatomy` | `active` | The `sleep 120` expired. Re-run section 2 of `steps.md`; `inactive` is not "broken", it is "finished". |
| 2 | `systemctl --user show -p ExecStart --value lab-anatomy` | one line containing `path=/usr/bin/sleep` **and** `argv[]=/usr/bin/sleep 120` | `argv[]=/usr/bin/sleep` with no `120` means you started the unit without the argument. |
| 3 | `systemctl --user show -p User --value lab-anatomy \| wc -c` | `1` (an empty line, not your username) | A username printed means you are reading a system unit — drop `--user` from nothing, instead confirm the unit name starts with `lab-`. |
| 4 | `systemctl --user show -p Transient -p UnitFileState --value lab-anatomy` | first line `yes`, second line empty | `no` means an installed unit took the name; run `./cleanup.sh`. |
| 5 | `systemctl --user show -p ControlGroup --value lab-anatomy` | starts with `/user.slice/user-<uid>.slice/user@<uid>.service/` and ends with `/lab-anatomy.service` | A path starting `/system.slice/` means the unit is a system unit. |
| 6 | `ps -o user= -p "$(systemctl --user show -p MainPID --value lab-anatomy)"` | your username, no whitespace | `root` means you are looking at a system service, which this lab never creates. |
| 7 | `systemctl --user list-dependencies lab-anatomy` | first line is exactly `lab-anatomy.service`; output contains `basic.target` and contains **no** `sysinit.target` | `sysinit.target` is a system-manager target; you omitted `--user`. |
| 8 | `systemctl --user show -p MainPID --value lab-anatomy` | a number > 0 | `0` = process already gone; restart the unit. |
| 9 | After `./cleanup.sh`: `systemctl --user is-active lab-anatomy` | `inactive` or `unknown` | `active` means cleanup did not stop the unit; run `systemctl --user stop lab-anatomy` and record why your cleanup missed it. |

## Explain-it-back rubric

Award yourself a pass only if you mention:

- that a **user unit runs as you**, so `User=` is empty, and that the user manager
  **cannot** set `User=` to another account (that needs a system unit and root);
- that the unit has **no unit file on disk** (`Transient=yes`, empty
  `UnitFileState`), so its whole definition lives in the running manager;
- that `Requires=` can fail a start while `After=` only orders;
- that the cgroup path under `user@<uid>.service` is the proof that this unit is
  supervised by your user manager and not by the system manager;
- one concrete difference between `is-active` and the process actually running
  (`MainPID` non-zero).
