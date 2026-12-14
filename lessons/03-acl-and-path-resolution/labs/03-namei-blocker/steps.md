# Lab 03 — Find the directory that blocks the path

**Tier:** 1 · **Time:** 15–30 min · **Outcome:** I can use `namei -l` to find the first
parent directory that blocks access, and fix it with the smallest `chmod`.

## Predict

Write your answer before running anything.

`/tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web/data/secret.txt` is mode `644`
and you own every component of the path. One middle directory lost its search bit.

1. Will `cat` on the file succeed? Why or why not?
2. Will `ls -l` of that middle directory still show the names inside it?
3. Which permission bit on which component is missing?
4. What is the **smallest** `chmod` that fixes it for you (not for everyone)?

## Run

All commands run on the host, as your normal user.

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/03-03-namei-blocker`, a list of five
paths from `stat`, and one line reading `drw-r--r-- 644` for `srv/opt/web`.
If it fails with `run this as your normal user, not root`, leave the root shell first.
If it fails with `missing 'namei'`, install nothing here — `namei` ships with
`coreutils`, so re-run `./bin/preflight.sh` and read the message.

### 2. Try to read the file

```bash
cat /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web/data/secret.txt
```

Expected: `cat: /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web/data/secret.txt: Permission denied`,
exit code 1.
What can go wrong: if it prints `deploy key: none, this is a fixture`, the blocker is
already fixed (maybe from an earlier run). Rerun step 1 to plant it again.

### 3. Ask the kernel where the walk stops

```bash
namei -l /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web/data/secret.txt
```

Expected: one line per component. The last three lines are the ones that matter:

```text
drwxr-xr-x gabrial gabrial opt
drw-r--r-- gabrial gabrial web
                            data - Permission denied
```

Note the shape: the blocking component is the last line that still shows a mode
(`web`, `drw-r--r--` — no `x` for anyone), and the very next line names the component
the kernel could not look up (`data`) and ends in `- Permission denied`.
What can go wrong: if `namei` prints `web` as `drwxr-xr-x`, the blocker is elsewhere —
read every line and find the one without an `x` in the class that applies to you.
Errors reading `/tmp/...` mean the lab directory is gone; rerun step 1.

### 4. Confirm the mode yourself

```bash
stat -c '%A %a %n' /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web
```

Expected: `drw-r--r-- 644 /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web`.
What can go wrong: `744` means you already applied the fix; rerun step 1 to replant.

### 5. See what read-without-search still allows

```bash
ls -l /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web
```

Expected: `ls: cannot access '.../web/data': Permission denied`, and the entry is listed
as `d????????? ? ? ? ? ?  data`. (`ls` with no `-l` would still print the *name* `data`,
because `r` lets you list names; without `x` you cannot read any attribute of them.)
What can go wrong: if the attributes print normally, `web` still has `x`; go back to
step 3.

### 6. Apply the minimum fix

```bash
chmod u+x /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web
```

Expected: no output, exit code 0; the directory is now `744`.
What can go wrong: `Operation not permitted` means you do not own the directory — this
lab only ever creates directories you own; if you see this, rerun step 1.

### 7. Re-run the walk

```bash
namei -l /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web/data/secret.txt
```

Expected: no `- Permission denied` line anywhere, and the `web` line now reads
`drwxr--r-- gabrial gabrial web`.
What can go wrong: a `Permission denied` line still present means you fixed a different
component — compare the perms column with step 3.

### 8. Read the file

```bash
cat /tmp/linux-security-lab/03-03-namei-blocker/srv/opt/web/data/secret.txt
```

Expected: `deploy key: none, this is a fixture`, exit code 0.
What can go wrong: still `Permission denied` → some other component upstream lacks `x`
for your uid; `namei -l` names it.

## Observe

`namei -l` answers one question per line: *can this uid search this component?* The
first line without an `x` in your column is the culprit, and everything after it is
unreachable no matter how open the file itself is.

Write in `notes.md`:

- The `namei -l` line for the blocker and the mode before and after your fix.
- One sentence explaining why the file's own `644` was irrelevant.
- The mode you chose and who it lets in (`744` = owner only).

## Explain it back

1. What exactly does the kernel check, in order, when you `cat` a path with five
   components?
2. Why is `chmod 777` on that directory a worse fix than `chmod u+x`?

## What breaks if I change this?

Predict first, then try one at a time:

- `chmod go+x` on `web` (mode `755`): your access works, but so does every other account
  on the machine. The fixture file is `644`, so "can traverse" becomes "can read".
- `chmod 777` on the directory: traverse *and* write for everyone. Anyone can now delete
  or rename `data` inside `web`. This is the classic "fix" that turns a bug into an
  incident.
- `chmod 644` on the *file* to "make it readable": changes nothing at all, because the
  walk never reaches the file. Mode changes below a blocked component are invisible
  until the component above it is fixed.
- Removing the `x` bit from a *file* (not a directory): harmless for reading, but you can
  no longer execute it. The bit means the same thing but is applied differently.

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/03-03-namei-blocker`.
