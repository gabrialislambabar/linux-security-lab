# Lab 01 — Read an ACL and predict the effective rights

**Tier:** 2 · **Time:** 15–30 min · **Outcome:** I can read `getfacl` and explain the
mask and effective rights.

## Predict

Write your answer before running anything.

`data/report.txt` is owned by `root:root`, mode `640`, and has this ACL:
`user:alice:rw-`, `user:bob:r--`, `mask::r--`.

1. Can `alice` read the file? Can she write to it?
2. Can `bob` read it?
3. What mode number will `stat -c %a` print — `660`, `640`, or `600`?
4. If you type `ls -l`, what single character at the end of the mode tells you an ACL
   exists?

Write the four answers in `notes.md` under "Command log" before step 2.

## Run

Everything after step 1 happens **inside the container shell**. You are root there.
`/lab` is the project, mounted read-only; the lab lives in the container's `/tmp`.

### 1. Setup (from the host, project root)

```bash
./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/labs/01-getfacl-read
```

Expected: `Lab directory: /tmp/linux-security-lab/03-01-getfacl-read`, then the ACL of
`data/report.txt` with a `mask::r--` line, then a root shell prompt inside the container.
If it fails with `Image linux-sec-lab:local not found`, run `./bin/sandbox.sh build`
first. If it says `This lab needs the disposable container`, you ran `setup.sh`
directly on the host — use the command above instead.

### 2. Read the ACL

```bash
getfacl -p /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
```

Expected output (shape, your uid numbers and paths are the same, `#effective:` is one
tab before the text):

```text
# file: /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
# owner: root
# group: root
user::rw-
user:alice:rw-		#effective:r--
user:bob:r--		#effective:r--
group::r--
mask::r--
other::---
```

What can go wrong: if you see `getfacl: Removing leading '/' from absolute path names`
on stderr you forgot `-p`; that is only a cosmetic message, not an error. If
`user:alice:` is missing, setup did not finish — rerun step 1.

### 3. Look at the mode, not the ACL

```bash
ls -l /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
```

Expected: `-rw-r-----+ 1 root root ...` — the trailing `+` means "this file has an ACL".
What can go wrong: if the `+` is missing, the ACL was removed (perhaps by `chmod` on some
filesystems or by `setfacl -b`); rerun setup.

### 4. Show the number behind the group slot

```bash
stat -c '%a %A %U:%G' /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
```

Expected: `640 -rw-r----- root:root`.
What can go wrong: if you see `660`, the mask is `rw-` — someone ran `chmod g+w`; the
group *bits* are the mask and `group::` itself is still `r--`. Rerun setup to reset.

### 5. Test alice: read

```bash
runuser -u alice -- cat /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
```

Expected: `quarterly numbers: revenue up 4%`.
What can go wrong: `Permission denied` means alice is blocked — check that `mask::` is
`r--` and not `---`, and that every directory in the path is searchable (`namei -l`).

### 6. Test alice: write (should fail)

```bash
runuser -u alice -- sh -c 'echo extra >> /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt'
```

Expected: a `Permission denied` line and exit code 1. Alice was **granted** `rw-` but the
mask cuts her to `r--`, so the write is refused.
What can go wrong: if the append succeeds, the mask is `rw-`: someone widened it. Check
with `getfacl -p` and rerun setup.

### 7. Test bob: read only

```bash
runuser -u bob -- cat /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
```

Expected: the same file contents, exit code 0, because `user:bob:r--` sits at the mask.
What can go wrong: `Permission denied` for bob means his entry is missing or the mask is
`---`; rerun step 2 and compare.

### 8. Read the directory's default ACL

```bash
getfacl -p /tmp/linux-security-lab/03-01-getfacl-read/shared
```

Expected: the three base entries (`user::rwx`, `group::r-x`, `other::---`) followed by
five `default:` lines, including `default:user:alice:rwx` and `default:mask::rwx`.
What can go wrong: no `default:` lines means the inheritance template was never set —
rerun setup. Remember: those lines are a template for *new* children, not rights on the
directory itself.

## Observe

Compare step 2 with step 6. The grant says `rw-`, the effect says `r--`. That gap is the
mask, and it is invisible in `ls -l` beyond the `+` sign.

Write these three lines in `notes.md`:

- The line in `getfacl` output that shows a grant being cut down.
- The mode number, and which group of bits the mask is stored in.
- One sentence: who does the mask protect — the file owner, the named user, or the group?

## Explain it back

1. In your own words: what is the mask, which entries does it cap, and which two entries
   does it never cap?
2. Why is "alice has `rw-` in the ACL" not the same statement as "alice can write"?

## What breaks if I change this?

Predict first: `chmod g+w` on a file that has an ACL changes **the mask**, not the group
entry.

```bash
chmod g+w /tmp/linux-security-lab/03-01-getfacl-read/data/report.txt
```

Then run `getfacl -p` again and predict what alice's effective rights are before you look.
The answer: `mask::rw-`, so `user:alice:rw-` now has no `#effective:` comment at all —
the ceiling was raised to her grant, and `group::r--` was not touched. Alice can write
again. That is a copy-paste `chmod` silently re-granting access, and it is why you read
`getfacl` after every mode change on a file with a `+`.

Revert with `chmod g-w` on the same path and confirm the mask is `r--` again.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/03-01-getfacl-read`. Then leave the container
with `exit` — it is started with `--rm`, so `alice`, `bob`, and everything in its `/tmp`
are discarded.
