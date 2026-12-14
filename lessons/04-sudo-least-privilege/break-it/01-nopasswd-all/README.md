# Case 01 — `NOPASSWD: ALL`

**Path:** `/tmp/linux-security-lab/04-break-it/01-nopasswd-all/90-alice.sudoers`

The file is a candidate policy, not installed. Read it as if it were.

```text
alice ALL=(ALL) NOPASSWD: ALL
```

## Answer before fixing

1. What can alice run, as which user, and with what authentication?
2. Why is this worse than `alice ALL=(ALL) ALL`?
3. If alice needs exactly one command (`/usr/bin/id`), write the minimal replacement.

## Fix and verify

Write the corrected line in `fixed.sudoers` in the same directory. Validate it
without installing:

```bash
visudo -cf /tmp/linux-security-lab/04-break-it/01-nopasswd-all/fixed.sudoers
```

<details><summary>Reveal the expected end state</summary>

```text
alice ALL=(root) NOPASSWD: /usr/bin/id
```

Only the one command, only as root, and `NOPASSWD` only because automation needs it.
If a password can be supplied, omit `NOPASSWD`. `ALL=(ALL) ALL` is broader than the
task and turns any alice process into a root path.

</details>
