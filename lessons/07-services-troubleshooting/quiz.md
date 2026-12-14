# Quiz — Lesson 07

Answer in your own words first. Then open the answers.

1. A unit's `systemctl --user show -p User` prints an empty line. Is the unit
   broken? Why?
2. `After=other.service` is in a unit, but `other.service` does not exist. What
   happens, and how is that different from `Requires=other.service`?
3. `systemctl --user start` returned `0` (success). Does that prove the program
   inside the unit is running? What do you check instead?
4. What does an exit status of `203/EXEC` tell you, and what is the first thing you
   look at?
5. `ss -ltnp 'sport = :8080'` shows a `LISTEN` line on `127.0.0.1:8080` whose
   `pid=` matches no process you started. Give two explanations and the one command
   that separates them.

## Answers
<details><summary>Show answers</summary>

1. No. In the **user manager** the unit already runs as you, so `User=` has no
   value and systemd leaves it empty. A non-empty `User=` in a user unit is the
   broken case: the user manager would refuse to set another user's identity. To
   see who a user unit really runs as, follow `MainPID` and run
   `ps -o user= -p <pid>`.
2. `After=` with a missing unit is ignored: systemd starts the unit and only uses
   `After=` for ordering when the other unit exists, so you get a silent no-op. If
   `Requires=` names a missing unit the transaction fails and nothing starts — a
   loud failure. Silent is more dangerous, because the service starts early and
   fails for a reason that is not in its own log.
3. No. `systemctl start` reports that systemd accepted the start job, not that your
   program stayed up. Check `systemctl --user is-active <unit>` (must be `active`)
   and then the journal for the process's own output.
4. systemd found the `ExecStart=` target but could not execute it — usually the
   path does not exist, or the file is not executable, or the `#!` interpreter is
   missing. Look at the `ExecStart=` path, then `ls -l` that exact path, then the
   journal line that says `Failed at step EXEC spawning ...`.
5. Either (a) another program already owns port 8080 — a program started earlier by
   you, or by another user, or (b) your own server died and something else took the
   port. `ps -o pid,user,args -p <pid>` settles it: if the owner is another user,
   `ss -p` would not even have shown you the `pid=` field, so a visible `pid=` on a
   "no process you started" socket usually means an old instance of your own server
   is still running. Separating command: `ps -o pid,user,lstart,args -p <pid>`.

</details>
