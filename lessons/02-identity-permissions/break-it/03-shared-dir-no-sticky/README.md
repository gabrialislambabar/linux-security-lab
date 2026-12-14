# Case 03 — shared directory without the sticky bit

**Path:** `/tmp/linux-security-lab/02-break-it/03-shared-dir-no-sticky/shared`

The directory is world-writable so a team can drop files into it. It contains
`alice-note.txt`.

## Inspect first

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/02-break-it/03-shared-dir-no-sticky/shared
```

## Answer before fixing

1. Why is a world-writable directory sometimes legitimate?
2. Without the sticky bit, can another user delete `alice-note.txt` even though they
   cannot write to the file itself?
3. What is the minimum mode that keeps the shared drop working but protects each
   owner's files?

## Fix and verify

Add the missing special bit only. Re-run `stat`; the mode string should end in `t`.

<details><summary>Reveal the expected end state</summary>

`drwxrwxrwt 1777`: `chmod +t shared` (or `chmod 1777 shared`). Everyone can still
create files; only a file's owner (or root) can delete or rename it. Do not remove
world-write: the shared drop is supposed to accept files from the team.

</details>
