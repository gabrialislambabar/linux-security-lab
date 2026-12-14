# Lab 04 — Write a Minimal Kernel Bug Report

**Tier:** 0 · **Time:** 25–40 min · **Outcome:** you can describe how a kernel security bug
reaches maintainers and write a minimal report they can act on.

## Predict

Write your answers in `notes.md` before you open the template:

1. Which single field, if missing, gets a report **deleted without a reply**?
2. "Latest mainline" — is that an acceptable affected version? Why not?
3. What is the difference between a normal bug and a security bug, in one sentence?
4. If you are not sure whether the issue is security-relevant, where do you send it?

## Run

Run from this lab's directory
(`lessons/01-kernel-processes-syscalls/labs/04-kernel-bug-report/`).

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/01-04-kernel-bug-report`, then `Created` for
`scenario.md` and `report-template.md`, then four commands. Exit status `0`.

If it fails: `ERROR: run this as your normal user, not root` — leave the root shell. Anything
else: re-run from the lab directory.

### 2. Read the scenario

```bash
cat /tmp/linux-security-lab/01-04-kernel-bug-report/scenario.md
```

Expected: a heading `# Scenario — read this first`, a bold sentence saying the observation is
**fictional**, then a quoted chat message and a list of allowed facts (`6.12.3` bad,
`6.11.7` good, reproducer `unshare -Ur id`).

What can go wrong: `No such file` means setup did not run. If you skip reading this file the
report will be generic and will not pass CHECK.

### 3. Read the template

```bash
cat /tmp/linux-security-lab/01-04-kernel-bug-report/report-template.md
```

Expected: ten `##` sections, numbered 1 to 10, each with a `TODO:` line. Section 5 is
`## 5. Bisect`; section 9 is `## 9. Is this a security bug?`.

What can go wrong: fewer than ten sections means the file was edited. Re-run `./setup.sh` —
it rebuilds the directory.

### 4. Make your working copy

```bash
cp /tmp/linux-security-lab/01-04-kernel-bug-report/report-template.md /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Expected: no output, exit status `0`. `report.md` exists and still has 10 `TODO:` lines.

What can go wrong: `cp: cannot stat` — re-run setup. Never edit `report-template.md` itself:
you want a clean before/after.

### 5. Write the report

```bash
"${EDITOR:-vi}" /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Expected: your editor opens `report.md`. Replace every `TODO:` with real content: keep the
version strings exact, number the reproducer steps, and state "not bisected" explicitly with
the two boundary versions. Save and quit.

What can go wrong: `vi: command not found` if you have no `$EDITOR` and no `vi` — use any
editor you have (`nvim`, `nano`, `micro`) with the same path. If you get lost in `vi`, press
`Esc` then `:q!` and use another editor; nothing is lost.

### 6. Check for leftovers

```bash
grep -n TODO /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Expected: **no output** and exit status `1`. Every placeholder is gone.

What can go wrong: exit status `0` with line numbers means you left a placeholder in. That is
exactly what a maintainer would see as an unfinished report — fix it and re-run.

### 7. Check the required fields are present

```bash
grep -c '^## ' /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Expected: `10`.

What can go wrong: `9` or fewer means a section was deleted. Add it back.

### 8. Confirm the version is exact

```bash
sed -n '/^## 1\./,/^## 2\./p' /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Expected: the section text plus a version string such as `v6.12.3` or `6.12.3`, and **no**
occurrence of the words `latest` or `mainline`.

What can go wrong: `latest` present means the report is unprocessable per the kernel docs —
replace it with the exact version.

### 9. Read it back once, out loud

```bash
cat /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
```

Expected: ten sections, plain text, no markdown tables or decorative formatting inside the
report body, and a reproducer a stranger could follow in under a minute.

What can go wrong: if you cannot follow your own reproducer, no maintainer will. Rewrite it
as numbered steps with the exact command and the exact expected output.

## Observe

Compare your draft with the four things the kernel documentation calls necessary
(`resources.md` links to it): affected version range, description of the problem with traces,
a reproducer, and the conditions. Then answer in `notes.md`:

- Which of the four was hardest for you, and why?
- Section 9 (security or not): what did you decide, and what is the boundary you named?
- Section 10: which parts of your report would you leave out of a *public* message?

## Explain it back

1. Why does a report without an exact version get dropped instead of triaged?
2. Why is a reproducer required even for a bug that looks obvious?
3. If the issue is security-relevant and you are unsure, what do you do — and why is that the
   safer mistake?

## What breaks if I change this?

- Delete section 1 (affected version). What happens to the report, according to the kernel
  docs? (Look for the word "processed" in `resources.md`'s second link.)
- Post the reproducer in a public mailing list for a suspected security bug. Who is harmed,
  and how is a reproducer different from a fix in that situation?
- Change "not bisected" to a guessed commit. What does that cost the maintainer, and what
  does it cost your credibility?

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/01-04-kernel-bug-report`. Copy the final report
text into `notes.md` first if you want to keep it — the lab directory is deleted. Do not send
this fictional report anywhere.
