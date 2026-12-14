# Lab 03 — Check installed files against the package database

**Tier:** 0 · **Time:** 15 min · **Outcome:** check installed package files against the package database.

## Predict

Write in `notes.md`: if a package's config file was edited by you, will
`pacman -Qkk` report it as "altered"? What about a new file you added to the
package's directory?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/05-03-package-check` and a
`sheet.md`. Exit `0`.

What can go wrong: `missing 'pacman'` means this is not an Arch system; skip to lab
04 and use the container later.

### 2. Check one package

```bash
pacman -Qkk bash
```

Expected: mostly silence, some `backup file: bash: /etc/skel/.bashrc (Modification
time mismatch)` lines, and a final line like
`bash: 270 total files, 0 altered files`. Exit `0`.

What can go wrong: `bash: ... altered files` with a non-zero count is real evidence
that installed files differ from the package. Do not "fix" it by reinstalling until
you know why.

### 3. Read the counts

```bash
pacman -Qkk bash 2>&1 | tail -3
```

Expected: the total/altered summary. `0 altered files` means every non-backup file
matches.

What can go wrong: `package 'bash' was not found` means the package is not installed;
pick one from `pacman -Q | head`.

### 4. Compare with a package you changed

```bash
pacman -Qkk filesystem 2>&1 | tail -3
```

Expected: a summary for `filesystem`; backup files may differ, altered files should be
`0` unless something changed them.

What can go wrong: a large total is normal. Focus on the altered count, not the total.

## Observe

`-Qkk` verifies size, mtime, and checksum for files owned by the package. Backup
files (usually under `/etc`) are allowed to differ because the administrator is
supposed to edit them; they are reported separately and excluded from "altered".
New files outside the package manifest are invisible to this check.

## Explain it back

1. Why are backup-file mismatches not counted as altered?
2. What kind of change would `-Qkk` miss completely?
3. Why is this check not a real-time integrity monitor?

## What breaks if I change this?

Predict only; do not modify system files:

- If you edited `/etc/skel/.bashrc`, would the altered count change?
- If you added `/usr/bin/not-in-any-package`, would `-Qkk bash` see it?
- If the package database itself were modified, what would this check compare against?

## Clean up

```bash
./cleanup.sh
```

Expected: scratch directory removed. No package was reinstalled or modified.
