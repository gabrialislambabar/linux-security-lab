# Lab 02 — Same size, same mtime, different bytes

**Tier:** 1 · **Time:** 20 min · **Outcome:** detect a change that preserves size and mtime.

## Predict

If you replace the first letter of a sentence with `X` and restore the original
mtime, which of these changes: file size, mtime, SHA-256? Write your answer first.

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/05-02-detect-tamper`, then
`message.txt` and `reference.txt`. Exit `0`.

### 2. Baseline and original metadata

```bash
cd /tmp/linux-security-lab/05-02-detect-tamper && sha256sum message.txt > baseline.sha256 && stat -c '%s bytes, mtime %y' message.txt
```

Expected: `baseline.sha256` created, then a size in bytes and the exact mtime.

What can go wrong: `No such file` means setup did not run.

### 3. Replace one byte in place

```bash
cd /tmp/linux-security-lab/05-02-detect-tamper && printf 'X' | dd of=message.txt bs=1 seek=0 conv=notrunc status=none
```

Expected: no output. The first byte is now `X`; nothing was added or removed.

What can go wrong: do **not** use `>>` or `>`; they change the size. `conv=notrunc`
is what keeps the file length.

### 4. Restore the old mtime

```bash
cd /tmp/linux-security-lab/05-02-detect-tamper && touch -r reference.txt message.txt
```

Expected: no output.

### 5. Compare metadata

```bash
cd /tmp/linux-security-lab/05-02-detect-tamper && stat -c '%s %y %n' reference.txt message.txt
```

Expected: both lines have the **same size and the same mtime**. Only the name
differs.

What can go wrong: if mtimes differ, `touch -r` used the wrong reference or the
filesystem does not store sub-second times as you expect. Repeat step 4.

### 6. Let the hash speak

```bash
cd /tmp/linux-security-lab/05-02-detect-tamper && sha256sum -c baseline.sha256; echo "exit=$?"
```

Expected: `message.txt: FAILED`, `sha256sum: WARNING: 1 computed checksum did NOT
match`, `exit=1`.

What can go wrong: `OK` means the byte replacement did not happen (check the `dd`
command).

### 7. Show the exact difference

```bash
cd /tmp/linux-security-lab/05-02-detect-tamper && cmp -l reference.txt message.txt
```

Expected: one line `1 124 130` — byte position 1 changed from octal `124` (`T`) to
`130` (`X`).

## Observe

`stat` is metadata; it cannot see inside the file. A rootkit or a careless edit can
preserve metadata (or fake it). A hash covers the bytes. That is why integrity
monitoring records hashes, not just `ls -l`.

## Explain it back

1. Why did size and mtime stay identical?
2. What did `cmp -l` tell you that `sha256sum` did not?
3. If the attacker also updates `baseline.sha256`, how would you detect the change?

## What breaks if I change this?

Predict, then test:

- Append one byte instead of replacing it. Does `stat` notice now? Does the hash?
- Copy the file and edit the copy. Which file fails the baseline?
- Use `sha256sum --check --quiet`. What changes in the output?

## Clean up

```bash
./cleanup.sh
```

Expected: directory removed, including both copies and the baseline.
