# CHECK — Lab 04

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Key pair, artifact, sheet, exit `0` | Re-run from the lab directory |
| 2 | Sign | `Write signature to artifact.txt.sig` | Missing signature: wrong working directory |
| 3 | Verify clean | `Good "file" signature for learner`, exit `0` | Use `allowed_signers`, not the `.pub` file; check `-I` matches |
| 4 | Tamper | `dd` changes one byte, no output | Size changed: `conv=notrunc` omitted |
| 5 | Verify tampered | `Signature verification failed`, non-zero exit (255 or 1) | `Good` means the byte did not change |
| 6 | Integrity vs authenticity | You say the hash was fine before tampering; the signature adds origin | Confusing the two fails the outcome |
| 7 | LSM list | `capability` present; `ima`/`evm` present on this machine | An absent `ima` is a valid observation; say so |
| 8 | IMA distinction | Measurement records; appraisal enforces | "IMA blocks everything" is wrong for measurement-only |
| 9 | No enforcement change | You did not write `/sys/kernel/security` | Any write there is a safety violation |
| 10 | Cleanup | Path removed | A leftover private key is a real risk |

## Explain-it-back rubric

A pass mentions: a hash gives integrity only; a signature gives authenticity from a
specific key; IMA measurement appends evidence to a kernel log; appraisal compares
against known-good values and denies access; and reading the LSM list does not enable
anything.
