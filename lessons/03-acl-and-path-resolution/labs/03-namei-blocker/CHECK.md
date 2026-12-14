# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `cat …/srv/opt/web/data/secret.txt` **before** the fix | `cat: …/secret.txt: Permission denied`, exit code **1** | Exit 0 → the blocker is already fixed (or setup was not run). Rerun `./setup.sh`. |
| 2 | `stat -c '%a' …/srv/opt/web` before the fix | `644` (displayed `drw-r--r--`) | `744` → the fix is already applied. `755`/`777` → someone widened it for other users. |
| 3 | `namei -l …/srv/opt/web/data/secret.txt` before the fix | The perms line just above `- Permission denied` is `drw-r--r-- … web`; the failing line reads `data - Permission denied` | A `Permission denied` line next to a component that *does* show `x` → look one line up; the perms-bearing line is the blocker. |
| 4 | `ls -l …/srv/opt/web` before the fix | `ls: cannot access '…/web/data': Permission denied` and the entry renders as `d?????????` | Normal attributes printed → `web` still has `x`; you are not looking at the planted blocker. |
| 5 | The `chmod` you used | `chmod u+x …/srv/opt/web`, leaving mode `744` | `chmod 755`, `chmod go+x`, or `chmod 777` → broader than needed: you granted search to other accounts. `chmod 644` on the file → wrong object entirely. |
| 6 | `stat -c '%a' …/srv/opt/web` after the fix | `744` | `755`/`777` → too wide. `644` → the chmod did not run. |
| 7 | `namei -l …/srv/opt/web/data/secret.txt` after the fix | No line containing `Permission denied`; the `web` line reads `drwxr--r--` | Still failing → the blocked component is a different one; fix that one instead, and say in `notes.md` which. |
| 8 | `cat …/srv/opt/web/data/secret.txt` after the fix | `deploy key: none, this is a fixture`, exit code **0** | `Permission denied` → rerun steps 3 and 7 and compare the two outputs line by line. |
| 9 | Your `notes.md` "Observe" block | Contains the blocker's `namei` line, `644 → 744`, and a sentence saying the file's own mode is irrelevant while a parent is unsearchable | Missing the "file mode is irrelevant" sentence → redo the Observe section. |

## Explain-it-back rubric

Award yourself a pass only if you mention:

- Path resolution walks **one component at a time**, and every directory on the way needs
  the **search (`x`) bit** for the acting uid; the file's own mode is only consulted at
  the very end.
- `r` on a directory lists **names**; `x` allows **reaching** what you already named.
  Without `x` you get names but `d?????????` attributes.
- `namei -l` prints one line per component; the blocker is the last line that still shows
  a mode, and the line after it names the lookup that failed with `- Permission denied`.
- The minimum fix is `chmod u+x` (mode `744`): restore search for the one account that
  needs it. `chmod 777` grants search **and** write **and** read to everyone.
- Changing the mode of anything *below* a blocked component changes nothing observable.
