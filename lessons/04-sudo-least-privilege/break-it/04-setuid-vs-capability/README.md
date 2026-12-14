# Case 04 — setuid root to bind one port

**Path:** `/tmp/linux-security-lab/04-break-it/04-setuid-vs-capability/python3-suid`

This is a root-owned copy of Python with mode `4755`. It exists only to run
`bind80.py`, which binds port 80.

## Answer before fixing

1. What does `4755` grant to anyone who executes this file?
2. Which single capability does `bind80.py` actually need?
3. Why is a root-owned setuid interpreter worse than a narrow capability?

## Fix and verify

Do not execute the setuid binary. Write the two commands that would replace it:
one to remove the setuid bit, one to add the minimum capability to a root-owned,
non-writable copy.

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/04-break-it/04-setuid-vs-capability/python3-suid
```

<details><summary>Reveal the expected end state</summary>

```bash
chmod u-s python3-suid
setcap cap_net_bind_service=ep python3-suid
```

The file must remain `root:root` and not writable by group/other (`755` at most).
A setuid Python runs **any** Python code as root; the capability grants only the
ability to bind a low port to this one binary. If the program can be replaced by a
non-root user, the capability is stolen too.

</details>
