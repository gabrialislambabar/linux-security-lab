# CHECK — Lab 03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Exit `0`, `sheet.md` exists | `missing pacman` is terminal for this lab |
| 2 | Command ran | A final summary line `<pkg>: N total files, M altered files` | No summary: package not installed; choose another |
| 3 | Exit status recorded | `0` when altered is `0` | Non-zero: read which files differ before doing anything |
| 4 | Backup lines understood | You say they are config files allowed to differ | Counting them as "altered" fails the check |
| 5 | Limits stated | New files and non-package files are invisible; the database is the reference | "It checks everything" is wrong |
| 6 | Real-time question | `-Qkk` is on-demand, not a monitor | Confusing it with IMA/auditd fails the outcome |
| 7 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: `-Qkk` compares package-owned files against the package database;
backup files are reported separately because admins edit them; altered counts cover
size/mtime/checksum mismatches; and the check is a point-in-time comparison, blind to
new files and database tampering.
