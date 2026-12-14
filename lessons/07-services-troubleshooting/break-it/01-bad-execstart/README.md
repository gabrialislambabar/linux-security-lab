# Case 01 — `ExecStart` points at nothing

**Unit:** `~/.config/systemd/user/lab-bad-exec.service`

## Inspect first

```bash
systemctl --user start lab-bad-exec
systemctl --user status lab-bad-exec --no-pager
systemctl --user cat lab-bad-exec
```

## Answer before fixing

1. Which exit code names "the executable could not be run"?
2. Which line of the unit is wrong?
3. What is the minimum fix: create the missing program, change `ExecStart` to an
   existing program, or remove the unit?

## Fix and verify

Edit only the unit (this is a lab unit). Point `ExecStart` at `/usr/bin/sleep 120`,
reload, restart, and confirm `is-active`. Quote the journal line that proves the
original cause.

<details><summary>Reveal the expected end state</summary>

`ExecStart=/usr/bin/sleep 120`; `systemctl --user daemon-reload`;
`systemctl --user restart lab-bad-exec`; `is-active` = `active`. The original
evidence was `status=203/EXEC` plus a journal line saying the path did not exist.
Creating a file named `definitely-not-installed` in `/usr/bin` would require root and
is not the right fix.

</details>
