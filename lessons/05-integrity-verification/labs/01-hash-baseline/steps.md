# Lab 01 — Build a hash baseline

**Tier:** 1 · **Time:** 15 min · **Outcome:** build a hash baseline and detect a change.

## Predict

Write in `notes.md`: if you rename a file without changing its bytes, does its hash
change? If you delete it, what does `sha256sum -c` report?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/05-01-hash-baseline` and three
files. Exit `0`.

If it fails: `run this as your normal user` means you are root.

### 2. Record the baseline

```bash
cd /tmp/linux-security-lab/05-01-hash-baseline && sha256sum app.conf notes.txt data.bin > baseline.sha256
```

Expected: no screen output; `baseline.sha256` now has three lines, each
`<64 hex characters>  <filename>`.

What can go wrong: if the file is empty, the redirection target was in the wrong
directory or the command failed. Use the `cd` shown.

### 3. Verify the clean state

```bash
cd /tmp/linux-security-lab/05-01-hash-baseline && sha256sum -c baseline.sha256
```

Expected: `app.conf: OK`, `notes.txt: OK`, `data.bin: OK`. Exit `0`.

What can go wrong: `no properly formatted checksum lines found` means the manifest is
empty or uses a different format.

### 4. Rename, do not edit

```bash
cd /tmp/linux-security-lab/05-01-hash-baseline && mv notes.txt notes-renamed.txt
```

Expected: no output. The bytes are unchanged; the path is not.

### 5. Verify again

```bash
cd /tmp/linux-security-lab/05-01-hash-baseline && sha256sum -c baseline.sha256; echo "exit=$?"
```

Expected: two `OK` lines, then `notes.txt: FAILED open or read`, then `exit=1`.

What can go wrong: a missing file is reported as `FAILED open or read`, not as a
hash mismatch. The distinction matters when you triage.

## Observe

The manifest binds a **path** to a **hash**. Renaming does not change the bytes, but
it changes the path the manifest looks for. Deleting gives a read failure; editing
gives a hash mismatch. Those are different evidence.

## Explain it back

1. Why does the manifest include names as well as hashes?
2. What is the difference between `FAILED` and `FAILED open or read`?
3. If an attacker edits the file and the manifest, what will this check report?

## What breaks if I change this?

Predict, then test:

- Add a new file. Does `sha256sum -c` notice it? (No; a manifest only checks listed
  paths.)
- Reorder the lines in the manifest. Does verification still work?
- Use `sha512sum` for the manifest and `sha256sum -c` to check. What happens?

## Clean up

```bash
./cleanup.sh
```

Expected: directory removed. Copy the manifest contents into `notes.md` if useful.
