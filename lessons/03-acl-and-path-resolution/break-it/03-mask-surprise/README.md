# Case 03 — the mask silently limits an ACL entry

**Path:** `/tmp/linux-security-lab/03-break-it/03-mask-surprise/upload.txt`

`getfacl` shows `user:alice:rwx`, but Alice still cannot write. The mask is `r--`.

## Inspect first

```bash
getfacl /tmp/linux-security-lab/03-break-it/03-mask-surprise/upload.txt
runuser -u alice -- sh -c 'echo test >> /tmp/linux-security-lab/03-break-it/03-mask-surprise/upload.txt'; echo "exit=$?"
```

## Answer before fixing

1. What is the effective permission for Alice, and which line sets the ceiling?
2. Why does `getfacl` show `rwx` when the effective right is only read?
3. What is the minimum fix: change Alice's entry, the mask, or the base mode?

## Fix and verify

Grant Alice the write she needs while keeping the group/other mode safe. Re-run
`getfacl` and check the `effective:` line, then retry the write.

<details><summary>Reveal the expected end state</summary>

```bash
setfacl -m u:alice:rw- /tmp/linux-security-lab/03-break-it/03-mask-surprise/upload.txt
```

The mask recalculates to include write, and `getfacl -e` shows
`user:alice:rw- #effective:rw-`. If the task really required execute too, use
`rwx` for both the entry and mask. Do not `chmod 666` the file to work around the
mask.

</details>
