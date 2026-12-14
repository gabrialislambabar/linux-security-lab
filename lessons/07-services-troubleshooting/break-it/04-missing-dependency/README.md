# Case 04 — a dependency that does not exist

**Unit:** `~/.config/systemd/user/lab-needs-missing.service`

## Inspect first

```bash
systemctl --user start lab-needs-missing
systemctl --user status lab-needs-missing --no-pager
systemctl --user list-units --all 'lab-*'
```

## Answer before fixing

1. What does `Requires=` mean, and what happens when the required unit is missing?
2. Is the `ExecStart` program the problem here?
3. What is the minimum fix: remove the requirement, create the missing unit, or mask
   the dependency?

## Fix and verify

Choose the fix that matches reality. If nothing is needed, remove both `Requires=` and
`After=`. If a dependency is real, create a valid `lab-missing.service` first. Reload,
start, and verify `is-active`.

<details><summary>Reveal the expected end state</summary>

For this fixture, removing `Requires=lab-missing.service` and
`After=lab-missing.service` is the minimum fix; the unit then starts as `sleep 120`.
The evidence was `Failed to start ... Unit lab-missing.service not found`, not a
203/EXEC. Do not create a fake dependency just to silence the error.

</details>
