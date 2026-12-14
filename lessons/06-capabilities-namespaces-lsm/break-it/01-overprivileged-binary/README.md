# Case 01 — a near-root capability on a trivial helper

**Path:** `/tmp/linux-security-lab/06-break-it/01-overprivileged-binary/admin-helper`

The helper is a copy of `true` with `cap_sys_admin=ep`.

## Inspect first

```bash
getcap /tmp/linux-security-lab/06-break-it/01-overprivileged-binary/admin-helper
```

## Answer before fixing

1. What can `CAP_SYS_ADMIN` do that an ordinary user cannot?
2. Does this helper need any capability to run `true`?
3. What is the minimum change: remove the capability, narrow it, or change the
   binary's owner?

## Fix and verify

Remove the capability. Re-run `getcap`; it should print nothing. Do not leave a
different capability behind.

<details><summary>Reveal the expected end state</summary>

`setcap -r admin-helper` (no output from `getcap`). `CAP_SYS_ADMIN` is effectively
"root without the UID": mount, namespace administration, and many device operations.
A binary that does nothing needs no capability at all. If the helper needed one
specific operation, name that capability instead.

</details>
