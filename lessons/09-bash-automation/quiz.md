# Quiz — Lesson 09

Answer from memory first, then check. Five questions, no trick wording.

1. A file is named `notes with space.txt`. In `for f in data/*; do printf '%s\n' $f; done`
   how many lines print for that one file, and what does `printf '%s\n' "$f"` print
   instead?
2. A script reports a usage error because the operator forgot an argument. Which exit
   code should it return, and why is `1` a worse choice than `2` here?
3. What is the difference between `count=$(grep -c error log)` piped into
   `tee -a report.txt` and the same data written with `>> report.txt`?
4. With `set -euo pipefail` active, why does the line `local value="$(cat missing.env)"`
   inside a function *not* stop the script?
5. `system-health.sh` cannot find `lscpu`. What must it print, what exit code should the
   script still return, and why must the report keep the other five sections?

## Answers

<details><summary>Show answers</summary>

1. Three lines: `data/notes`, `with`, `space.txt` — the unquoted `$f` is split into
   words on whitespace. The quoted form prints exactly one line,
   `data/notes with space.txt`, because double quotes keep the value as a single word.
2. `2`. Exit code `2` is the convention for "you called me wrong" (bad usage) and keeps
   it separate from `1`, "I ran and something failed". A caller can then tell a
   mistyped command apart from a real failure without reading the error text.
3. `tee -a report.txt` writes the data to the file *and* shows it on the terminal, so
   you see what was recorded while the pipeline runs; `>> report.txt` only appends to
   the file and prints nothing. Both append rather than truncate; `>` and `tee` without
   `-a` would overwrite.
4. Because the exit status of that line is the status of `local`, the builtin, which
   succeeds. `set -e` only sees the last command's status, so the failed `cat` is
   invisible: `value` becomes empty and the script carries on. The fix is to declare
   `local value` first and assign on its own line, so the failing command's status is
   the one the shell checks — or to test the input file explicitly before reading it.
5. It must print a recognisable line such as `MISSING: lscpu` (plus a fallback count if
   it has one), still exit `0` for the overall report, and still emit all six section
   headings. A report that silently drops a section, or that fails the whole run because
   one optional probe is absent, is the failure mode the lab exists to prevent.

</details>
