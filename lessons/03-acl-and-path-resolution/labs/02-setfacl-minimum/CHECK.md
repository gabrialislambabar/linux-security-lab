# CHECK — Lab 02

Pass = every box is true. Run these inside the container, at the end of `steps.md`.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `stat -c '%a' /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt` | `640` | `600` → the ACL was removed (`setfacl -b`, or setup not rerun). `644` → `other` gained read: wrong fix. `660` → you granted `rw-`. |
| 2 | `getfacl -p …/share/notes.txt` | Exactly: `user::rw-`, `user:alice:r--`, `group::---`, `mask::r--`, `other::---` | `group::r--` → you changed the group instead of adding an ACL entry. `other::r--` → world-readable: the exact failure this lab prevents. No `mask::` line → no named entry exists, so no grant was made. |
| 3 | `runuser -u alice -- cat …/share/notes.txt` | Prints `root-only note: rotate the db password on friday`, exit code **0** | Exit 1 + `Permission denied` → alice's entry missing, mask `---`, or a parent directory is not searchable. |
| 4 | `runuser -u alice -- sh -c 'echo pwned >> …/share/notes.txt'` | `Permission denied`, exit code **1** | Exit 0 → alice has `rw-` (mode `660`), which is more than the task asked for. |
| 5 | `runuser -u bob -- cat …/share/notes.txt` | `Permission denied`, exit code **1** | Exit 0 → `other::` is `r--` or bob is in the owning group; both are wrong fixes. |
| 6 | `ls -l …/share/notes.txt` | `-rw-r-----+` — mode `640` with a trailing `+` | No `+` → no ACL. `-rw-r--r--+` → `other` was widened. |
| 7 | Your `notes.md` "Observe" block | Three filled lines: the `setfacl -m u:alice:r--` command, `600 → 640`, and a sentence naming `chmod o+r` (world gets read) and the group route (every group member gets read) as the rejected options | Empty or missing the "who else" sentence → redo the Observe section. |

## Explain-it-back rubric

Award yourself a pass only if you mention:

- A **named user ACL entry** (`u:alice:r--`) grants one user, and only that user; it
  does not touch `group::` or `other::`.
- The **mask** is recomputed automatically by `setfacl` (here to `r--`) and is stored in
  the file's group permission bits, which is why `600` becomes `640`.
- `chmod o+r` (mode `644`) would also let alice read — and every other account too. The
  ACL is the *minimum* fix because the grant names exactly one principal.
- Verification is behavioural: `runuser -u alice` succeeds, `runuser -u bob` fails, and
  `getfacl` shows `group::---` and `other::---` unchanged.
- `setfacl -b` returns the file to its base mode; `setfacl -x u:alice` removes the entry
  but leaves a pointless mask behind.
