# Case 01 — ACL wider than the task

**Path:** `/tmp/linux-security-lab/03-break-it/01-acl-too-wide/app.conf`

`app.conf` is `root:root 640` with an extra ACL entry: `alice:rwx`. Alice should only
be able to read it.

## Inspect first

```bash
getfacl /tmp/linux-security-lab/03-break-it/01-acl-too-wide/app.conf
runuser -u alice -- cat /tmp/linux-security-lab/03-break-it/01-acl-too-wide/app.conf
runuser -u alice -- sh -c 'echo changed >> /tmp/linux-security-lab/03-break-it/01-acl-too-wide/app.conf'
```

## Answer before fixing

1. Which ACL entry grants more than the task needs?
2. What is the minimum ACL change: remove the entry, reduce it to read, or change the
   owner?
3. Why is the mask relevant even after you change the named entry?

## Fix and verify

Change the named entry to read-only. Do not remove the file's `640` mode and do not
make it world-readable. Re-run `getfacl` and the write test (it should fail).

<details><summary>Reveal the expected end state</summary>

```bash
setfacl -m u:alice:r-- /tmp/linux-security-lab/03-break-it/01-acl-too-wide/app.conf
```

`getfacl` shows `user:alice:r--` and an effective mask that still permits read. The
write attempt fails. The owner and group mode bits stay `640`.

</details>
