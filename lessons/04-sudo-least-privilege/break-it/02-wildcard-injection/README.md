# Case 02 — wildcard in a sudoers command

**Path:** `/tmp/linux-security-lab/04-break-it/02-wildcard-injection/90-find.sudoers`

```text
alice ALL=(root) NOPASSWD: /usr/bin/find *
```

The operator intended a read-only log cleanup. `cleanup.sh` calls `sudo find ...`.

## Answer before fixing

1. Why does `*` not mean "a harmless argument" here?
2. `find` has options that execute another program. Which ones?
3. What is the minimum rule that allows only the intended cleanup?

## Fix and verify

Write a corrected policy in `fixed.sudoers`. You do not need to run the exploit;
explain it. If you want to see the shape safely, run `find` without sudo on a
throwaway directory.

<details><summary>Reveal the expected end state</summary>

Remove the wildcard and name the exact command line, or better, wrap the cleanup in
a root-owned script that validates its arguments and allow only that script:

```text
alice ALL=(root) NOPASSWD: /usr/local/sbin/clean-lab-logs
```

`find` can run `-exec`/`-execdir`/`-delete`; a wildcard lets alice choose those
arguments. A sudoers wildcard is not a sandbox.

</details>
