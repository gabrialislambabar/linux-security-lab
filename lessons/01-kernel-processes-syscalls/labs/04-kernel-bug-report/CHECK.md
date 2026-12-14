# CHECK — Lab 04

Pass = every box is true. This lab is graded as a **four-field rubric**: version, reproducer,
expected, actual — plus the bisect statement and the routing decision.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `./setup.sh` | exit `0`; `Lab directory: /tmp/linux-security-lab/01-04-kernel-bug-report`; both `scenario.md` and `report-template.md` exist | Missing files: re-run setup; it wipes and recreates the directory |
| 2 | `report.md` exists | `test -f .../report.md` exits `0` and contains `10` lines starting `## ` (`grep -c '^## '` → `10`) | 9 or fewer = a section was deleted; copy the template again |
| 3 | **Field 1 — version** | Section 1 contains `6.12.3` (or `v6.12.3`) **and** the last-known-good `6.11.7`, and contains neither `latest` nor `mainline` | A vague version ("recent kernel") is an automatic fail — that is the field that gets reports dropped |
| 4 | **Field 2 — reproducer** | Section 2 contains the literal command `unshare -Ur id` and says it runs as an unprivileged user; steps are numbered and a stranger could follow them | "It happens sometimes" is not a reproducer; a reproducer without the exact command is a fail |
| 5 | **Field 3 — expected** | Section 3 states `uid=0(root)` (the namespace's root, explicitly *not* host root) | An empty or "it should work" statement is a fail |
| 6 | **Field 4 — actual** | Section 4 quotes `uid=65534(nobody)` and the `dmesg` line `user: uid 1000 has no mapping in user namespace`, and mentions exit status `0` | Paraphrasing the error without the exact text loses the evidence |
| 7 | Bisect | Section 5 contains a commit id (12+ hex characters) **or** the exact words `not bisected` together with both boundary versions `6.11.7` and `6.12.3` | A guessed commit is worse than "not bisected" — fail it |
| 8 | No placeholders | `grep -n TODO report.md` prints nothing and exits `1` | Exit `0` with line numbers = unfinished report |
| 9 | Security classification | Section 9 answers yes/no and names a trust boundary (or states that none is crossed on a correctly configured system) | "Maybe" with no boundary named is a fail |
| 10 | Routing | Section 10 names either the subsystem maintainers plus `security@kernel.org`, or the public lists, and says which parts stay out of a public message | "I'd tweet it" is a fail |
| 11 | `notes.md` recorded | all three Observe answers present, with at least one sentence each | Copying the template text into notes is not a pass |
| 12 | Cleanup | `Removed /tmp/linux-security-lab/01-04-kernel-bug-report`; the path no longer exists | Leftover directory means cleanup did not run |

## Explain-it-back rubric

- Award yourself a pass only if you mention: that an **exact version or commit** is required
  because "latest mainline" and distro kernels are not processable; that a **reproducer** is
  what makes a bug actionable and a missing one makes the report unverifiable; that the
  private path (`security@kernel.org`) exists for bugs that cross a trust boundary, and that
  the **reproducer never goes public** even when the fix does; and that "not bisected" is an
  acceptable, honest answer whereas a guessed commit is not.
- Also required: your own sentence naming the trust boundary in section 9 of your report.
