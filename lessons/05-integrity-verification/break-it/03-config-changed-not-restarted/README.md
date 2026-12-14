# Case 03 — the file changed, the process did not

**Path:** `/tmp/linux-security-lab/05-break-it/03-config-changed-not-restarted/`

`config.txt` says `listen_port=9090`, but `loaded.log` shows the service started with
`8080`. `server.pid` is stale.

## Inspect first

```bash
cd /tmp/linux-security-lab/05-break-it/03-config-changed-not-restarted
cat config.txt loaded.log server.pid
sha256sum config.txt
```

## Answer before fixing

1. Is the config file corrupt? Is the running service using it?
2. What evidence tells you the process has an old value in memory?
3. What is the minimum safe action: edit the file, restart the service, or both?

## Fix and verify

There is no live service in this fixture. Write the correct operational sequence and
what you would check after it. If you want a real check, start a trivial process that
reads `config.txt` once, edit the file, and observe that the process still reports the
old value.

<details><summary>Reveal the expected end state</summary>

The file is valid; the **running process** is stale. Update the file if needed, then
restart the service so it re-reads configuration, and verify the new value from the
service's own status/logs — not from the file. For a real unit:
`systemctl --user try-restart <unit>` and then read the journal. Editing the file is
not the fix; the process must reload or restart.

</details>
