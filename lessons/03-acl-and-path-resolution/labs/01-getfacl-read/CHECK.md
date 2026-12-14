# CHECK — Lab 01

Pass = every box is true. Run these inside the container, after step 1 of `steps.md`.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `getfacl -p /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt` | Six base/ACL lines: `user::rw-`, `user:alice:rw-` (with `#effective:r--`), `user:bob:r--`, `group::r--`, `mask::r--`, `other::---` | Missing `user:alice:` → rerun setup. Missing `#effective:` on alice → the mask is `rw-` (someone ran `chmod g+w`). |
| 2 | The `#effective:` text on alice's line | Exactly `#effective:r--`, one tab after `user:alice:rw-` | `#effective:rw-` → mask widened. No `#effective:` at all → mask equals the grant. |
| 3 | `stat -c '%a' …/data/report.txt` | `640` | `660` → mask is `rw-`. `600` → the ACL is gone (`getfacl` shows no named users). |
| 4 | `ls -l …/data/report.txt` | Mode `-rw-r-----` **ending in `+`** | No `+` → no ACL on the file. `-rw-rw----` → mask widened. |
| 5 | `runuser -u alice -- cat …/data/report.txt` | Prints `quarterly numbers: revenue up 4%`, exit code **0** | Exit 1 + `Permission denied` → a directory in the path lost `x`, or the mask is `---`. Check with `namei -l`. |
| 6 | `runuser -u alice -- sh -c 'echo extra >> …/data/report.txt'` | `Permission denied`, exit code **1** | Exit 0 → alice really can write; the mask is `rw-`, not `r--`. |
| 7 | `runuser -u bob -- cat …/data/report.txt` | Same contents, exit code **0** | Exit 1 → bob's entry is missing or the mask is `---`. |
| 8 | `getfacl -p /tmp/linux-security-lab/03-01-getfacl-read/shared` | Contains `default:user:alice:rwx` **and** `default:mask::rwx`; the access entries are `user::rwx`, `group::r-x`, `other::---` | No `default:` lines → setup did not finish. `default:mask::r-x` → the default grant was lost. |
| 9 | Your `notes.md` "Observe" block | Three filled lines: the `#effective:` line, `640` with "mask lives in the group bits", and a sentence naming the mask as a ceiling over named entries + group | Empty block → do it now; the quiz asks the same thing. |

## Explain-it-back rubric

Award yourself a pass only if you mention:

- The mask is a **ceiling**: it caps every **named user** entry, every **named group**
  entry, and the **owning group** entry — but never `user::` (owner) or `other::`.
- Effective rights = granted rights **cut down to** the mask; `getfacl` prints the
  result after `#effective:`.
- POSIX stores the mask in the file's **group permission bits**, which is why a `0600`
  file becomes `0640` and why `chmod g+w` on an ACL file changes the mask.
- The `+` in `ls -l` is the only hint that a file has an ACL; `ls -l` alone cannot tell
  you what alice may do.
- `runuser -u alice -- …` is the test that matters: the ACL is a claim, running as the
  user is the evidence.
