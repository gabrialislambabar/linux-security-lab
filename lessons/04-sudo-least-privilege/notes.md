# Notes — Lesson 04

## Command log

| Command | What it did | What I learned |
|---|---|---|
|  |  |  |

## Explain it back

1. What does `sudo` check before running a command, and what does it log?
2. Why is `alice ALL=(ALL) NOPASSWD: ALL` worse than
   `alice ALL=(root) NOPASSWD: /usr/bin/id`?
3. Why does a wildcard in a sudoers command (`/usr/bin/find *`) create an injection
   risk?
4. What does a dedicated service user remove that `chmod 600` alone does not?
5. Which systemd option stops a compromised service from gaining new privileges, and
   which one hides `/tmp`?

## What breaks if I change this?

Write a prediction, then test only inside the container. Example: "If I remove
`NOPASSWD:` from alice's rule, what happens to a script that runs `sudo -n`?"
