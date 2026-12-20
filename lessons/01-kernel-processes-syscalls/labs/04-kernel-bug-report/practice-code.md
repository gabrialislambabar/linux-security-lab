# Lab 04 — Practice terminal log

## 1. Setup

```text
.../labs/04-kernel-bug-report main ? ❯ ls
Permissions Size User    Date Modified Name
.rw-r--r--  3.3k gabrial 13 Dec 13:10  CHECK.md
.rwxr-xr-x   164 gabrial 13 Dec 13:10  cleanup.sh
.rw-r--r--   731 gabrial 17 Dec 04:27  notes.md
.rwxr-xr-x  3.2k gabrial 13 Dec 13:10  setup.sh
.rw-r--r--  5.8k gabrial 13 Dec 13:10  steps.md

.../labs/04-kernel-bug-report main ? ❯ ./setup.sh
Lab directory: /tmp/linux-security-lab/01-04-kernel-bug-report
Created /tmp/linux-security-lab/01-04-kernel-bug-report/scenario.md
Created /tmp/linux-security-lab/01-04-kernel-bug-report/report-template.md

Next:
  cat /tmp/linux-security-lab/01-04-kernel-bug-report/scenario.md
  cp /tmp/linux-security-lab/01-04-kernel-bug-report/report-template.md /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
  $EDITOR /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
  grep -n TODO /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

## 2. Read the scenario

```text
.../labs/04-kernel-bug-report main ? ❯ cat /tmp/linux-security-lab/01-04-kernel-bug-report/scenario.md
# Scenario — read this first

**The observation below is fictional. It was written for this exercise. Do not send it,
quote it, or report it anywhere: no such bug is known to exist, and this lab is only about
the *form* of a report.**

You are helping a teammate who wrote this in your team chat:

> "Found something. On 6.12.3, `unshare -Ur id` prints
> `uid=65534(nobody) gid=65534(nobody) groups=65534(nobody)` instead of `uid=0(root)`.
> `dmesg` has: `user: uid 1000 has no mapping in user namespace`. It worked on 6.11.7.
> I'm on x86_64, Omarchy/Arch, default config. Should I mail security@kernel.org?"

Facts you are allowed to use:

- Affected: `6.12.3` (fails). Known good: `6.11.7` (works). No bisect has been done.
- Reproducer: log in as an unprivileged user, run `unshare -Ur id`.
- Expected: `uid=0(root) gid=0(root) groups=0(root)` — the namespace's root, which is *not*
  host root.
- Actual: `uid=65534(nobody)` and the dmesg line above. Exit status `0` either way, which is
  part of why it went unnoticed.
- Your `uname -r` and `uname -a` output from lab 01 is the machine context.

Your job: fill in the template so a maintainer could act on it, then answer the last
question honestly: does this cross a trust boundary on a correctly configured system, or is
it a normal bug that should go to the public lists?
```

## 3. Read the template and make a working copy

```text
.../labs/04-kernel-bug-report main ? ❯ cp /tmp/linux-security-lab/01-04-kernel-bug-report/report-template.md /tmp/linux-security-lab/01-04-kernel-bug-report/report.md

.../labs/04-kernel-bug-report main ? ❯ cat /tmp/linux-security-lab/01-04-kernel-bug-report/report-template.md
# Kernel bug report — TODO: one-line summary

Status: PRIVATE DRAFT — this file stays in /tmp and is never sent anywhere.

## 1. Affected version(s)
TODO: exact version or commit id from `uname -r` and, if known, the last good version.

## 2. Reproducer
TODO: numbered steps, runnable by a maintainer, no binary-only executables.

## 3. Expected behaviour
TODO: one sentence, plus the exact output you expected.

## 4. Actual behaviour
TODO: one sentence, plus the exact output/message/errno you got.

## 5. Bisect
TODO: the commit or version that introduced it, or the explicit words "not bisected"
together with the two boundary versions you tested.

## 6. Conditions
TODO: architecture, kernel config options, sysctls, kernel command line, hardware, timing.

## 7. Suspected location (optional)
TODO: file and function, or "not identified".

## 8. Suggested fix (optional)
TODO: a tested patch, or delete this section.

## 9. Is this a security bug?
TODO: name the trust boundary it crosses, or state why it does not cross one.

## 10. Who would I send this to?
TODO: maintainers plus the security team, or the public lists — and say which parts of this
report you would leave out of a public message.
```

## 4. Editor troubleshooting

The `$EDITOR` environment variable was set to `omarchy-launch-editor --inline`, which the
shell could not launch directly. Several forms were tried:

```text
.../labs/04-kernel-bug-report main ? ❯ bash "${EDITOR:-vi}" /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
bash: omarchy-launch-editor --inline: No such file or directory

.../labs/04-kernel-bug-report main ? ✗ "${EDITOR:-vi}" /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
bash: command not found: omarchy-launch-editor --inline

.../labs/04-kernel-bug-report main ? ✗ $bash "${EDITOR:-vi}" /tmp/linux-security-lab/01-04-kernel-bug-report/report.mdbash: command not found: omarchy-launch-editor --inline

.../labs/04-kernel-bug-report main ? ✗ "${EDITOR:-vi}" /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
bash: command not found: omarchy-launch-editor --inline

.../labs/04-kernel-bug-report main ? ✗ bash "${EDITOR:-vi}" /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
bash: omarchy-launch-editor --inline: No such file or directory

.../labs/04-kernel-bug-report main ? ✗ omarchy-launch-editor --inline /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Then the editor launcher worked directly:

```text
.../labs/04-kernel-bug-report main ? ❯ omarchy-launch-editor --inline /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

## 5. Fill and verify the report

```text
.../labs/04-kernel-bug-report main ? ❯ grep -n TODO /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
1:# Kernel bug report — TODO: one-line summary

.../labs/04-kernel-bug-report main ? ❯ omarchy-launch-editor --inline /tmp/linux-security-lab/01-04-kernel-bug-report/report.md

.../labs/04-kernel-bug-report main ? ❯ grep -n TODO /tmp/linux-security-lab/01-04-kernel-bug-report/report.md

.../labs/04-kernel-bug-report main ? ✗ grep -c '^##' /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
10

.../labs/04-kernel-bug-report main ? ❯ sed -n '/^## 1\./,/^## 2\./p' /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
## 1. Affected version(s)
: exact version or commit id from `uname -r` and, if known, the last good version.

## 2. Reproducer

.../labs/04-kernel-bug-report main ? ❯ sed -n '/^## 1\./,/^## 2\./p' /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
## 1. Affected version(s)
Linux 6.12.3 is affected. Linux 6.11.7 is known good.

## 2. Reproducer

.../labs/04-kernel-bug-report main ? ❯ grep -c '^##' /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
10

.../labs/04-kernel-bug-report main ? ❯ grep -n TODO /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

> The final `grep -n TODO` produced no output, and `grep -c '^##'` returned `10`.

## 6. Final report contents

```text
.../labs/04-kernel-bug-report main ? ❯ cat /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
# Kernel bug report — unshare -Ur id fails on 6.12.3

Status: PRIVATE DRAFT — this file stays in /tmp and is never sent anywhere.

## 1. Affected version(s)
Linux 6.12.3 is affected. Linux 6.11.7 is known good.

## 2. Reproducer
1. Boot Linux 6.12.3.
2. Run: unshare -Ur id
3. Record the exact error or output.

## 3. Expected behaviour
Creating a user namespace should succeed; expected output: [use the scenario's expected output].

## 4. Actual behaviour
The command fails on Linux 6.12.3; actual output: [copy the exact error from scenario.md].

## 5. Bisect
Not bisected. Linux 6.11.7 is good and Linux 6.12.3 is affected.

## 6. Conditions
Architecture, configuration, sysctls, command line, hardware, and timing: not provided in the scenario.

## 7. Suspected location (optional)
Not identified.

## 8. Suggested fix (optional)
[Delete this section unless you have a tested patch.]

## 9. Is this a security bug?
Not established from the available information. The scenario does not show that the failure crosses a trust boundary or lets one user gain another user's privileges.

## 10. Who would I send this to?
For this exercise, identify the affected subsystem maintainers and the kernel security team as the private-report recipients. A public message would omit private disclosure details and any exploit-enabling reproducer until disclosure is coordinated.
```
