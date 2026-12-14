# Case 03 — a world-writable deploy script

**Path:** `/tmp/linux-security-lab/09-break-it/03-world-writable-script/deploy.sh`

The script is mode `777`. Anyone who can reach the directory can edit what it will run
the next time an administrator executes it.

## Inspect first

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/09-break-it/03-world-writable-script/deploy.sh
```

## Answer before fixing

1. Which mode bits allow another user to modify the script?
2. The script is owned by you and not run by root here. Why is it still a bad pattern?
3. What is the minimum mode for a script that only the owner edits and runs?

## Fix and verify

Set the minimum mode and re-check with `stat`. Do not change the owner to root; that
would require privilege and is not the issue.

<details><summary>Reveal the expected end state</summary>

`-rwxr-xr-x 755` (or `750` if a group should run but not edit it). `chmod 755
deploy.sh`. World-writable executable scripts are an injection path wherever a
privileged process later runs them.

</details>
