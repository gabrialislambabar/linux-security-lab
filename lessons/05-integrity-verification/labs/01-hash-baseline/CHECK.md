# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Three files, exit `0` | Re-run from the lab directory |
| 2 | Baseline | `baseline.sha256` has 3 lines; each hash is 64 hex chars, then two spaces, then the name | Short or empty file: the redirection ran in the wrong directory |
| 3 | Clean verify | 3 × `OK`, exit `0` | A `FAILED` on a fresh baseline means the file changed between steps |
| 4 | Rename | `notes.txt` gone, `notes-renamed.txt` present | `mv` failed: check for an existing target |
| 5 | Post-rename verify | 2 × `OK`, `notes.txt: FAILED open or read`, exit `1` | A hash mismatch instead of a read failure means the bytes changed too |
| 6 | Explanation | You distinguish path binding, read failure, and hash mismatch | "It failed" without which failure is incomplete |
| 7 | Attack question | You say editing both file and manifest defeats this check | Missing this fails the integrity outcome |
| 8 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: the manifest binds path + hash; a rename preserves bytes but breaks
the path lookup; a missing file is a read failure; and a hash baseline cannot detect
an attacker who can rewrite both the file and the baseline (you need a signature or
offline copy).
