# CHECK — Lab 04

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Unit file exists, exit `0` | No user manager: use a desktop session |
| 2 | First start | May exit `0`; within a second the unit is `failed` | If it stays active, the unit is not the broken one |
| 3 | Status clue | `status=203/EXEC` | Another code: read the journal before changing anything |
| 4 | Journal | `Failed to execute ... servr.sh: No such file or directory` | No line: unit never ran |
| 5 | Unit inspected | `ExecStart=.../servr.sh` | A different path means you read another unit |
| 6 | Fix | Path changed to `server.sh` | Editing the script instead of the unit is a different fix |
| 7 | Reload | `daemon-reload` ran after the edit | Skipping it can leave the old unit loaded |
| 8 | Active | `is-active` prints `active` | `activating`/`failed`: read the journal again |
| 9 | Listening | `ss -tlnp` shows `127.0.0.1:8095` | Active but no socket: wrong port or process |
| 10 | Cleanup | Unit removed, lab dir gone, no `lab-broken` unit | A leftover unit is a real system change |

## Explain-it-back rubric

A pass states: 203/EXEC means the executable could not be executed; the journal is the
evidence; a unit edit needs `daemon-reload`; `is-active` only says the process is
running, not that it serves the expected port; and verification needs the socket and
the journal.
