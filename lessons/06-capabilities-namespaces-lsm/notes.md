# Notes — Lesson 06

## Command log

| Command | What it did | What I learned |
|---|---|---|
|  |  |  |

## Explain it back

1. Why does a normal shell show `CapEff: 0000000000000000` while root shows many
   bits?
2. What does the bounding set prevent, even if a file capability is present?
3. Inside `unshare -Ur`, why does `stat` say `0:0` but the host says `1000:1000`?
4. What is the difference between a PID namespace and mounting a new `/proc`?
5. Which LSM is always present, and why is it first in the list?

## What breaks if I change this?

Write a prediction first. Example: "If I run `unshare -n` without `--mount-proc`,
which namespaces actually change, and what does `ps` show?"
