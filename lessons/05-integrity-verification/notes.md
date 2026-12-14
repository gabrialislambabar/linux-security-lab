# Notes — Lesson 05

## Command log

| Command | What it did | What I learned |
|---|---|---|
|  |  |  |

## Explain it back

1. Why can two files have identical size and mtime but different hashes?
2. What does a valid signature prove that a matching SHA-256 hash does not?
3. What is the difference between IMA measurement and IMA appraisal?
4. Why is a package database check (`pacman -Qkk`) not a substitute for a file
   integrity monitor?
5. If an attacker can edit both the file and the manifest, what do you need to
   detect the change?

## What breaks if I change this?

Write a prediction first. Example: "If I preserve mtime but change one byte, which
tool notices — `stat`, `sha256sum`, or both?"
