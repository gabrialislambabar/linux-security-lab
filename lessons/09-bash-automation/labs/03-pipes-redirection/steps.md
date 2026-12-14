# Lab 03 — Pipelines and redirection into a report

**Tier:** 1 · **Time:** 20–30 min · **Outcome:** I can combine redirection and pipes
into a report.

## Predict

Write your answer before running anything: `events.log` has 12 lines, of which some say
`status=denied` and some say `status=ok`. If you build a report where the first line is
written with `>` and every later line with `>>`, how many lines does `report.txt` end up
with? And what happens to `report.txt` if you use `>` on the *second* line as well?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/09-03-pipes-redirection`, then
`events.log` and `verify-report.sh`, then a note that the fixture has 12 lines: 8 `ok`
and 4 `denied`.

If it fails: an `ERROR:` line names the cause. A failed setup leaves no partial report,
because the report is something you build by hand.

### 2. Enter the lab directory

```bash
cd /tmp/linux-security-lab/09-03-pipes-redirection
```

Expected: no output.

What can go wrong: `cd: no such file or directory` — run `./setup.sh` again.

### 3. Count the input before you trust any number

```bash
wc -l events.log
```

Expected: `12 events.log` — twelve lines, and the file ends with a newline.

What can go wrong: `11` means the last line has no trailing newline, which changes every
`wc -l` result below. Re-run `./setup.sh` to restore the fixture.

### 4. Start the report with a timestamp — note the single `>`

```bash
date '+Report generated %F %T' > report.txt
```

Expected: no output. `report.txt` now exists and contains one line such as
`Report generated 2025-01-31 14:02:55`.

What can go wrong: `date: invalid format` means the quotes were mangled in copy-paste.
Nothing at all in the file means the redirection was written `>>` into a directory you
cannot write.

### 5. Append the total with `>>`

```bash
printf 'total=%s\n' "$(wc -l < events.log)" >> report.txt
```

Expected: no output; `report.txt` gains the line `total=12`.

What can go wrong: `total=12 events.log` means you dropped the `<` inside `$(...)`, so
`wc` printed a filename too.

### 6. Append the denied count

```bash
printf 'denied=%s\n' "$(grep -c 'status=denied' events.log)" >> report.txt
```

Expected: no output; the line `denied=4` is appended.

What can go wrong: `denied=0` means `grep` was given the wrong pattern; `denied=` with
nothing means the `$(...)` was single-quoted and never ran.

### 7. Append the ok count

```bash
printf 'ok=%s\n' "$(grep -c 'status=ok' events.log)" >> report.txt
```

Expected: no output; the line `ok=8` is appended.

What can go wrong: `ok=0` means the pattern matched nothing — remember `status=ok` is a
substring of no other status here. If you see an error and exit code 1, `grep -c`
returned 1 for zero matches; with `-e` in a script that would stop the run.

### 8. Add the sub-heading for the breakdown

```bash
printf 'denied-by-user:\n' >> report.txt
```

Expected: no output; the line `denied-by-user:` is appended.

What can go wrong: `denied-by-user:\n` printed literally means you used `echo` instead of
`printf`, or dropped the `%s`.

### 9. The whole breakdown in one pipeline

```bash
grep 'status=denied' events.log | sed -E 's/.*user=([a-z]+).*/\1/' | sort | uniq -c | sort -rn | awk '{printf "%s %s\n", $1, $2}' | tee -a report.txt
```

Expected: three lines on the screen *and* appended to the file, in this order:

```text
2 alice
1 carol
1 bob
```

What can go wrong: lines with leading spaces (`      2 alice`) mean the `awk` stage is
missing, so `uniq -c`'s padding reached the file. `2 carol` first means the `sed` stage
extracted the wrong field. `1 bob` before `1 carol` means `sort -rn` was replaced by plain
`sort -n` (the reverse flag also reverses the tie-break). Nothing on screen but three lines
in the file means `tee` was replaced by `>>`, and you lost the feedback loop.

### 10. Read the finished report

```bash
cat report.txt
```

Expected: 8 lines — the timestamp, `total=12`, `denied=4`, `ok=8`, `denied-by-user:`,
`2 alice`, `1 carol`, `1 bob`.

What can go wrong: only one line means step 4's `>` was used again later. Five lines
means the three breakdown lines were never appended.

### 11. Verify the format mechanically

```bash
./verify-report.sh
```

Expected: eight `ok:` lines and then `PASS: format`, exit code `0`.

What can go wrong: each `FAIL:` line names exactly one wrong field, so fix that field
only. `FAIL: 9 lines, expected 8` means you appended something extra.

### 12. `>` versus `>>` on a scratch file

```bash
printf 'first\n' > scratch.txt
```

Expected: no output; `scratch.txt` contains one line.

What can go wrong: nothing; this is a scratch file entirely inside the lab directory.

### 13. Append to the same file

```bash
printf 'second\n' >> scratch.txt
```

Expected: no output; the file keeps `first` and gains `second`.

What can go wrong: if the file only holds `second`, you typed `>` — that is exactly the
mistake this pair of steps exists to show.

### 14. Prove both lines survived

```bash
cat -n scratch.txt
```

Expected: `     1	first` and `     2	second` — two numbered lines.

What can go wrong: one numbered line means the second write truncated the file.

### 15. Send only the error stream to a file

```bash
grep 'status=denied' missing.log 2>> errors.txt
```

Expected: no stdout, and the command fails with exit code `2`. `errors.txt` is created
and contains `grep: missing.log: No such file or directory`.

What can go wrong: the error text appearing on the terminal instead of in the file means
you wrote `>>` instead of `2>>`. An empty `errors.txt` with the text on screen means the
redirection was placed before the pattern.

### 16. Compare the two files by size

```bash
wc -l report.txt errors.txt
```

Expected: `8 report.txt` and `1 errors.txt`.

What can go wrong: `9 report.txt` means something extra was appended; `0 errors.txt`
means step 15's redirection did not apply.

## Observe

The report was built by five independent commands, each writing exactly one fact. Two
used `>>`, one used `>`, one used `tee -a`. That is why you can rebuild it at any time
and get the same eight lines: nothing in it depends on the order you happened to run
them in, only on the fixture. `verify-report.sh` checks the *shape* — numbers and
headings — so a plausible-looking report with a wrong count fails immediately.

`tee -a` is the only stage that both shows and stores a line, which is why it belongs at
the end of a pipeline you are still learning.

Write in `notes.md` under **Command log**: the command that wrote the timestamp, the one
command that produced three report lines, and the one that captured stderr. Under
**Explain it back**, write the difference between `>`, `>>`, `2>>`, and `|`.

## Explain it back

1. What is the difference between `>` and `>>`, and which one would silently destroy a
   report you have already built?
2. Why does `grep ... | tee -a report.txt` show output while `grep ... >> report.txt`
   shows nothing, even though both record the same lines?
3. Why was `sort -rn` needed after `uniq -c` rather than before it?

## What breaks if I change this?

Changing any `>>` to `>` keeps only that one line and the report fails step 11 with
`FAIL: 8 lines` turned into `FAIL: 1 lines`. Dropping `-c` from `uniq` merges duplicate
users into one unnumbered line, so `2 alice` disappears and the verifier names it.
Replacing `tee -a` with `tee` (no `-a`) truncates `report.txt` at that point, which is the
same damage as `>` but harder to see. Run `./verify-report.sh` after each change and watch
which single line turns into `FAIL:`.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/09-03-pipes-redirection`.
