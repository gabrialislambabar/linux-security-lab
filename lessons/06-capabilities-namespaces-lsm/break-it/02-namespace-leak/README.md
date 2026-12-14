# Case 02 — the PID namespace leaks the host view

**Path:** `/tmp/linux-security-lab/06-break-it/02-namespace-leak/repro.sh`

`repro.sh` creates a PID namespace (`unshare -p --fork`) but `ps` still shows the
host process table.

## Inspect first

```bash
cat /tmp/linux-security-lab/06-break-it/02-namespace-leak/repro.sh
/tmp/linux-security-lab/06-break-it/02-namespace-leak/repro.sh
```

## Answer before fixing

1. Did `unshare -p` create a new PID namespace? How can you tell from `$$`?
2. Why does `ps` still show host PIDs?
3. What flag makes `/proc` match the new namespace, and why is it needed?

## Fix and verify

Edit `repro.sh` to add the missing flag, then run it. The process list should shrink
to the new namespace's processes (usually just the shell and `ps`).

<details><summary>Reveal the expected end state</summary>

Use `unshare -p --fork --mount-proc bash -c ...`. The PID namespace changes PID
numbering, but `/proc` is a mount: without mounting a fresh procfs inside the
namespace, tools read the old host `/proc` and see host processes. This is a view
bug, not a kernel escape.

</details>
