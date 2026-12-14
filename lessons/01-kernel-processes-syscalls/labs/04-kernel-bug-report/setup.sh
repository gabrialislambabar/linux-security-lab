#!/usr/bin/env bash
# tier: 0
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "01-04-kernel-bug-report")"
printf 'Lab directory: %s\n' "$LAB"

cat > "$LAB/scenario.md" <<'SCENARIO_EOF'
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
SCENARIO_EOF

cat > "$LAB/report-template.md" <<'TEMPLATE_EOF'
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
TEMPLATE_EOF

printf 'Created %s\n' "$LAB/scenario.md"
printf 'Created %s\n' "$LAB/report-template.md"
printf '\nNext:\n'
printf '  cat %s/scenario.md\n' "$LAB"
printf '  cp %s/report-template.md %s/report.md\n' "$LAB" "$LAB"
printf '  $EDITOR %s/report.md\n' "$LAB"
printf '  grep -n TODO %s/report.md\n' "$LAB"
