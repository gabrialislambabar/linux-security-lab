# Case 02 — unnecessary setuid

**Path:** `/tmp/linux-security-lab/02-break-it/02-setuid-own-binary/deploy-helper`

This is a copy of `/usr/bin/true`, owned by **you**, with the setuid bit set. Because
you are not root, it does not give root here — but the bit is still wrong, and the
same pattern on a root-owned binary is a privilege-escalation risk.

## Inspect first

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/02-break-it/02-setuid-own-binary/deploy-helper
```

## Answer before fixing

1. Which special bit is set, and what would it do if the owner were root?
2. What does the program actually need to do? Does it need the owner's identity?
3. What is the minimum change: remove the bit, change the owner, or both?

## Fix and verify

Remove the special bit without changing ordinary execute permissions. Re-check with
`find ... -perm /4000`, which should now return nothing.

<details><summary>Reveal the expected end state</summary>

Mode `755`, no setuid bit: `chmod u-s deploy-helper`. The helper needs only ordinary
execute permission. If it truly needed one root power, the next lesson replaces
setuid with a specific capability or a dedicated service user.

</details>
