# Lab 04 — setuid, setgid, sticky

**Tier:** 1 · **Time:** 20 min · **Outcome:** explain setuid/setgid/sticky and find them.

## Predict

Before running anything, write in `notes.md`:

1. Which bit makes a program run as the file's owner?
2. Which bit makes a new file in a directory inherit the directory's group?
3. Which bit stops you deleting someone else's file in a shared directory?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/02-04-special-bits`, a
`classify.md` sheet, and four fixtures. Exit `0`.

If it fails: `run this as your normal user` means you are root. Files created by
root would make the setuid demo misleading.

### 2. Read all modes

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/02-04-special-bits/*
```

Expected: `setuid-demo` shows `-rwsr-xr-x 4755`, `setgid-demo` shows
`-rwxr-sr-x 2755`, `shared-drop` shows `drwxrwxrwt 1777`, `team-dir` shows
`drwxrwsr-x 2775` (plus the `classify.md` file).

What can go wrong: the `s`/`t` letters replace the matching `x`. `S`/`T` (capital)
means the special bit is set but the execute bit is not; that is a common
misconfiguration, not what these fixtures show.

### 3. Find them mechanically

```bash
find /tmp/linux-security-lab/02-04-special-bits -perm /6000 -printf '%M %p\n'
```

Expected: `setuid-demo`, `setgid-demo`, and `team-dir` (the directory's setgid bit
is a `2000` bit too). Note `-perm /6000` means "any of these bits", unlike
`-perm 6000` which means "both".

What can go wrong: no output means you typed `-perm 6000` on systems where both
bits must match; use `/6000`.

### 4. setgid on a directory

```bash
touch /tmp/linux-security-lab/02-04-special-bits/team-dir/after.txt
```

Expected: the new file is created with the directory's group (yours here), not
your primary group if they differ. Then:

```bash
stat -c '%A %a %G %n' /tmp/linux-security-lab/02-04-special-bits/team-dir/after.txt
```

Expected: group matches `team-dir`'s group and mode is `644` (your umask still
decides the mode; setgid on the directory only supplies the group).

What can go wrong: the group is the same for both because this is a single-user
fixture. The mechanism is what matters: the directory's setgid bit supplies the
group for new entries.

### 5. Sticky bit has no effect on file contents

```bash
stat -c '%A %a %n' /tmp/linux-security-lab/02-04-special-bits/shared-drop
```

Expected: `drwxrwxrwt 1777`. Anyone can create files; only an owner (or root) can
delete their own. You cannot test the "someone else" half without a second user;
state that explicitly in `notes.md`.

What can go wrong: `drwxrwxrwx 777` means the sticky bit is missing — that is the
break-it case later.

## Observe

Fill `classify.md`. The octal digit order is `setuid setgid sticky` before the
three permission triads: `4755`, `2755`, `1777`, `2775`.

## Explain it back

1. Why does Linux ignore setuid on a shell script? (The interpreter opens the file;
   the kernel does not honour setuid for `#!` scripts.)
2. Setgid on a file vs setgid on a directory: two different behaviours. State both.
3. What exactly does the sticky bit protect in `/tmp`?

## What breaks if I change this?

Predict, then check with `stat` only (do not execute anything as root):

- `chmod u-s setuid-demo` — what does the owner column lose?
- `chmod g-s team-dir` — what happens to the group of the next file created there?
- `chmod o+t shared-drop` on an already-`1777` directory — any change? (No; explain
  idempotence.)

## Clean up

```bash
./cleanup.sh
```

Expected: removed directory. Nothing outside `/tmp` changed.
