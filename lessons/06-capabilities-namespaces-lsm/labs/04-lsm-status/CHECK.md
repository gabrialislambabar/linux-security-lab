# CHECK — Lab 04

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Sheet exists, exit `0` | Re-run as your normal user |
| 2 | LSM list | Comma-separated list including `capability` | Empty/missing: securityfs not mounted; report it |
| 3 | Current label | A label or an empty line, recorded honestly | Do not invent `unconfined` if the output is empty |
| 4 | Lockdown | A list with the active mode in brackets | Missing: not compiled in |
| 5 | securityfs entries | At least `lsm` and `lockdown` | Empty: module issue, not a lab failure |
| 6 | DAC vs MAC | One concrete example of each | "MAC is stronger" without an example is incomplete |
| 7 | IMA distinction | Presence ≠ appraisal enforcement | Missing this fails the outcome |
| 8 | Cleanup | Path removed | `Nothing to remove` means setup never ran |

## Explain-it-back rubric

A pass mentions: DAC = owner-controlled mode bits/ACLs; MAC = administrator policy
that the owner cannot override; LSM checks run after DAC in list order; `capability`
is always first; and IMA/EVM in the list does not by itself block writes.
