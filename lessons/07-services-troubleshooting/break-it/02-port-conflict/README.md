# Case 02 — two units, one port

**Units:** `lab-port-a.service`, `lab-port-b.service`, both try
`127.0.0.1:8090`.

## Inspect first

```bash
systemctl --user start lab-port-a
systemctl --user start lab-port-b
systemctl --user status lab-port-b --no-pager
journalctl --user -u lab-port-b -b --no-pager | tail -5
ss -tlnp | grep 8090
```

## Answer before fixing

1. Which unit owns the port first?
2. Is the second failure a permission problem or an address conflict?
3. What is the minimum fix: stop A, change B's port, or run both as root?

## Fix and verify

Change only B's port to 8091. Reload, start both, and verify two separate LISTEN
lines. Do not stop A unless the requirement is that only one run.

<details><summary>Reveal the expected end state</summary>

`lab-port-b.service` uses `--bind 127.0.0.1` on port `8091`; after `daemon-reload` and
`restart`, `ss -tlnp` shows both 8090 and 8091, owned by different PIDs. The journal
error was `Address already in use` / `OSError: [Errno 98]`, not a permissions error.

</details>
