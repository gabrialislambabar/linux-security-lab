# Case 03 — the wrong capability for the job

**Path:** `/tmp/linux-security-lab/06-break-it/03-wrong-capability/`

`python3-helper` has `cap_net_raw=ep`. The program it runs only needs to bind port 80.
As `alice`, it still fails.

## Inspect first

```bash
getcap /tmp/linux-security-lab/06-break-it/03-wrong-capability/python3-helper
runuser -u alice -- /tmp/linux-security-lab/06-break-it/03-wrong-capability/python3-helper /tmp/linux-security-lab/06-break-it/03-wrong-capability/bind80.py
```

## Answer before fixing

1. What does `CAP_NET_RAW` allow? Does that include binding a low port?
2. Which capability is the minimum for port 80?
3. What must happen to the old capability before adding the new one?

## Fix and verify

Replace the capability (do not stack both). Verify with `getcap`, then run the bind
again as alice. The helper must stay root-owned and not writable by alice.

<details><summary>Reveal the expected end state</summary>

```bash
setcap cap_net_bind_service=ep python3-helper
```

`getcap` shows only `cap_net_bind_service=ep`; alice's run prints `bound 80`.
`CAP_NET_RAW` grants raw packet sockets — a much broader power that does not help
with binding. If the file were writable by alice, she could replace the binary and
inherit the capability, so keep it `root:root` and `755`.

</details>
