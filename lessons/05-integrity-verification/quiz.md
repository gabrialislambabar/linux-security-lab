# Quiz — Lesson 05

1. You change one byte in the middle of a 1 MB file and restore its mtime with
   `touch -r`. Which changes: size, mtime, SHA-256, all three?
2. What does `sha256sum -c manifest.sha256` exit with when one file differs?
3. What does a valid signature prove that a hash does not?
4. What is the difference between IMA measurement and IMA appraisal?
5. Why is `pacman -Qkk bash` not enough to detect a new rootkit?

## Answers

<details><summary>Show answers</summary>

1. Only the hash changes. Size stays the same (one byte replaced, not added) and
   mtime is restored. This is exactly why hash baselines exist.
2. Non-zero (typically `1`), and it prints `FAILED` for that path.
3. Authenticity: the file was signed by the holder of a specific private key. A hash
   only proves the bytes match a value someone gave you.
4. Measurement records a hash in a log (evidence) without blocking anything.
   Appraisal compares against a known-good value and refuses access/execution when it
   does not match (enforcement).
5. It only checks files owned by packages against the package database. A new file,
   a modified config outside a package, or a changed package database entry can be
   missed.

</details>
