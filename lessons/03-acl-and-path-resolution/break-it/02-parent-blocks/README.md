# Case 02 — a parent directory blocks the service

**Path:** `/tmp/linux-security-lab/03-break-it/02-parent-blocks/opt/app/bin/run.sh`

`run.sh` is `755`, but `opt/app` is `760 root:root`. Bob cannot traverse the parent
directory, so he cannot execute the script by path.

## Inspect first

```bash
namei -l /tmp/linux-security-lab/03-break-it/02-parent-blocks/opt/app/bin/run.sh
runuser -u bob -- /tmp/linux-security-lab/03-break-it/02-parent-blocks/opt/app/bin/run.sh
```

## Answer before fixing

1. Which component blocks Bob, and which missing permission is it?
2. Is the script's own mode the problem?
3. What is the minimum change that lets Bob execute it without making the directory
   world-readable?

## Fix and verify

Decide the requirement: Bob needs execute/traverse on `opt/app` and the `bin`
directory, and read/execute on the script. Prefer group ownership over "other" if Bob
is in the service group. Re-run `namei -l` and the command.

<details><summary>Reveal the expected end state</summary>

Either add Bob to the owning group and use `chmod 750 opt/app`, or, if Bob is
legitimately "other", `chmod o+x opt/app` (mode `761`). The script stays `755`. The
minimum fix is the narrowest identity change plus the missing execute bit — not
`chmod -R 777`.

</details>
