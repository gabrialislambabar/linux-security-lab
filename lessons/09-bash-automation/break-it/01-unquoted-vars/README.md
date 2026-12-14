# Case 01 — unquoted variables split filenames

**Path:** `/tmp/linux-security-lab/09-break-it/01-unquoted-vars/backup.sh`

The `data/` directory contains `a file.txt` and `b.txt`. Only one backup survives, and
the name with a space is mangled.

## Inspect first

```bash
cd /tmp/linux-security-lab/09-break-it/01-unquoted-vars
bash -x backup.sh
ls -la backup
```

## Answer before fixing

1. Which expansion splits `a file.txt` into two words?
2. Why does `ls data` make it worse than a glob?
3. What is the minimum safer loop for these filenames?

## Fix and verify

Rewrite the loop so each path stays one argument. Clear `backup/`, run the script, and
confirm both files exist with their exact names.

<details><summary>Reveal the expected end state</summary>

```bash
for f in data/*; do
  [[ -f "$f" ]] || continue
  cp -- "$f" backup/
done
```

or `find data -type f -print0 | while IFS= read -r -d '' f; do cp -- "$f" backup/; done`.
Quote every expansion, use `--` to stop option parsing, and never parse `ls`.

</details>
