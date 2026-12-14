# Lab 02 — Grant the minimum ACL to one user

**Tier:** 2 · **Time:** 15–30 min · **Outcome:** I can grant the minimum ACL to one extra
user without changing group or other access.

## Predict

Write your answer before running anything.

`share/notes.txt` is `root:root`, mode `600`. You need alice — and only alice — to read it.

1. Which single `setfacl` command does that?
2. After it runs, what does `stat -c %a` print: `600`, `640`, or `644`?
3. What will `group::` and `other::` say in `getfacl` afterwards?
4. Two other ways to let alice read exist: `chmod o+r` and adding alice to root's group.
   For each, say who *else* gains access.

## Run

Steps 2–8 run **inside the container shell** started in step 1.

### 1. Setup (from the host, project root)

```bash
./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/labs/02-setfacl-minimum
```

Expected: `Lab directory: /tmp/linux-security-lab/03-02-setfacl-minimum`, then the
baseline `getfacl` (only `user::rw-`, `group::---`, `other::---`) and `-rw-------` from
`ls -l`, then a root shell inside the container.
If it fails with `Image linux-sec-lab:local not found`, run `./bin/sandbox.sh build`.
If it prints `This lab needs the disposable container`, you ran `setup.sh` on the host.

### 2. Confirm the baseline: alice is locked out

```bash
runuser -u alice -- cat /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
```

Expected: `cat: /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt: Permission denied`,
exit code 1.
What can go wrong: if alice can already read it, the mode is not `600` — run
`stat -c '%a'` on the file and rerun step 1.

### 3. Grant read to alice only

```bash
setfacl -m u:alice:r-- /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
```

Expected: no output, exit code 0. (`setfacl` is silent when it succeeds.)
What can go wrong: `Operation not supported` means the filesystem under `/tmp` has no
ACL support — inside the container's `/tmp` this should not happen; report it in
`notes.md` instead of switching to `chmod`.

### 4. Prove bob is still locked out

```bash
runuser -u bob -- cat /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
```

Expected: `Permission denied`, exit code 1. Bob is "other", and `other` is still `---`.
What can go wrong: if bob reads it, you widened `other` (`chmod o+r`) instead of using
the ACL; rerun step 1 and then step 3 exactly.

### 5. Prove alice is allowed

```bash
runuser -u alice -- cat /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
```

Expected: `root-only note: rotate the db password on friday`, exit code 0.
What can go wrong: `Permission denied` for alice means her entry is not `r--` or the
mask is `---`. Check with `getfacl -p` in the next step.

### 6. Read the ACL after the grant

```bash
getfacl -p /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
```

Expected:

```text
# file: /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
# owner: root
# group: root
user::rw-
user:alice:r--
group::---
mask::r--
other::---
```

What can go wrong: if `group::` shows `r--`, you used `chmod`/`chgrp` and changed the
group, not the ACL. If `other::` shows `r--`, you granted the world.

### 7. Compare the mode number before and after

```bash
stat -c '%a %A' /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt
```

Expected: `640 -rw-r-----`.
What can go wrong: `600` means the ACL was dropped. `644` means `other` gained read —
the exact mistake this lab is about. Note that the `r--` you see in the group slot is
the **mask**, not the group's rights: `getfacl` said `group::---`.

### 8. Confirm alice still cannot write

```bash
runuser -u alice -- sh -c 'echo pwned >> /tmp/linux-security-lab/03-02-setfacl-minimum/share/notes.txt'
```

Expected: `Permission denied`, exit code 1.
What can go wrong: if the append succeeds you granted `rw-`, not `r--`; fix it with
`setfacl -m u:alice:r--` and re-check.

## Observe

The file went from "only root" to "root and alice". No group changed, `other` is still
`---`, and the only visible difference in `ls -l` is `+` and one group-slot character
that is really the mask.

Write in `notes.md`:

- The exact `setfacl` line you used and why `r--` and not `rw-`.
- The before/after `stat -c %a` values.
- One sentence naming the two ways you did **not** use (`chmod o+r`, adding alice to a
  privileged group) and who would have gained access through each.

## Explain it back

1. Why is a named-user ACL narrower than `chmod o+r` for the same "let alice read" goal?
2. `group::---` is still empty, yet `ls -l` shows an `r` in the group slot. Explain the
   contradiction in one sentence.

## What breaks if I change this?

Predict first, then try one change at a time:

- `setfacl -m u:alice:rw-` — the mask is recomputed to `rw-`, alice can now rewrite the
  note, and `stat -c %a` becomes `660`. You just turned a read grant into write.
- `setfacl -x u:alice` — removes the entry, but the mask stays `r--`, so `stat -c %a`
  stays `640` and `ls -l` still shows `+`. Ugly but harmless; `setfacl -b` clears
  everything and returns the file to `600`.
- `chmod 644` — the fast, wrong fix: every user on the box can now read the note. The
  mask makes this worse than it looks, because `chmod 644` sets the mask to `r--` *and*
  `other` to `r--`.

Ask yourself for each: does the change alter the **grant** (who is listed), the
**ceiling** (mask), or the **base mode** (owner/group/other)? Only the first two are
ACL edits; the third changes the file for everyone.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/03-02-setfacl-minimum`. Then `exit` the
container — it is disposable, so the users and the file go with it.
