# Lab 04 — Deliver the system health report

**Tier:** 1 · **Time:** 30–40 min · **Outcome:** deliver `system-health.sh` with six sections and one handled failure.

## Predict

Write in `notes.md`: if `df` is missing, should the whole report fail or should that
section say "unavailable"? What should the script's exit code be then?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/09-04-health-report`, a
`system-health.sh`, and a `shim/` directory without `df`. Exit `0`.

If it fails: `run this as your normal user` means you are root.

### 2. Read before running

```bash
sed -n '1,80p' /tmp/linux-security-lab/09-04-health-report/system-health.sh
```

Expected: the script with six echo headings and one `TODO` above the `df` line.

What can go wrong: if you cannot find the TODO, you are reading another file.

### 3. Normal run

```bash
cd /tmp/linux-security-lab/09-04-health-report && ./system-health.sh
```

Expected: six sections on screen and in `reports/system-health.txt`; exit `0`.

What can go wrong: `lscpu: command not found` means the tool is genuinely absent; note
it and continue with the sections you can produce.

### 4. Force the failure

```bash
cd /tmp/linux-security-lab/09-04-health-report && PATH="$PWD/shim" /usr/bin/bash system-health.sh reports/no-df.txt; echo "exit=$?"
```

Expected **before the fix**: `df: command not found`, exit `127`. That is the failure
you must handle.

What can go wrong: if it succeeds, the shim still contains `df`; check `ls shim/df`.

### 5. Fix the failure path

Edit `system-health.sh` and replace the bare `df` line with a guarded version:

```bash
if command -v df >/dev/null 2>&1; then
  df -h --output=source,size,used,avail,pcent,target | head -10
else
  echo "df unavailable"
fi
```

Use your editor or `nano`; this is a lab file under `/tmp`.

### 6. Run both cases again

```bash
cd /tmp/linux-security-lab/09-04-health-report && ./system-health.sh reports/with-df.txt && PATH="$PWD/shim" /usr/bin/bash system-health.sh reports/no-df.txt; echo "exit=$?"
```

Expected: the normal report is complete; the second report contains `df unavailable`
in the disk section and exits `0` (the failure was handled, not fatal).

What can go wrong: exit `127` means the guard is missing or on the wrong line.

### 7. Lint if available

```bash
command -v shellcheck >/dev/null && shellcheck /tmp/linux-security-lab/09-04-health-report/system-health.sh || echo "shellcheck not installed (optional)"
```

Expected: no warnings, or the fallback message. Do not install anything to pass.

## Observe

The report is a pipeline into `tee`: the same bytes go to the screen and the file. The
failure path is a policy decision: a missing optional tool should not erase the other
five sections. Exit `0` with a visible "unavailable" is honest; a silent empty section
is not.

## Explain it back

1. Why does `set -euo pipefail` make the unguarded `df` fatal?
2. What is the difference between `command -v df` and running `df`?
3. Why is `tee` useful for a report you also want to see?
4. What would you change to make the script exit non-zero when any section is
   unavailable?

## What breaks if I change this?

Predict, then test:

- Remove `pipefail`. Does the `df | head` pipeline still fail the script?
- Redirect the report with `>` instead of `tee`. What do you lose on screen?
- Use `date` instead of `date -Is`. Which part of the timestamp changes?

## Clean up

```bash
./cleanup.sh
```

Expected: the lab directory, reports, shim, and script are removed. Copy your final
`system-health.sh` somewhere safe first if you want to keep it.
