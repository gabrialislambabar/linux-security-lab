# Case 01 — world-writable config

**Path:** `/tmp/linux-security-lab/02-break-it/01-world-writable-config/app.conf`

An application reads this file at startup. It contains a database password.

## Inspect first

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/02-break-it/01-world-writable-config/app.conf
```

## Answer before fixing

1. What exactly is wrong: owner, group, or mode?
2. Who can change the password now, and what can they do with that access?
3. What is the **minimum** mode for a config that only the application's user should
   read and write? (The file is not shared with a group.)

## Fix and verify

Change only the mode. Then re-run the `stat` command and say which digit changed.

<details><summary>Reveal the expected end state</summary>

`-rw------- 600` for the owning user. `chmod 600 app.conf` is the minimum.
`chmod 777` is not a fix; it makes the problem worse. If another service in the
same group needed to read it, `640` would be the minimum instead.

</details>
