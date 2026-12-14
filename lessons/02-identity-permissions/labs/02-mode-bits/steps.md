# Lab 02 — Owner, group, other: an allow/deny matrix

**Tier:** 2 · **Time:** 25 min · **Outcome:** read `ls -l`/`stat` and compute the access decision for owner, group, and other.

## Predict

`alice` owns every fixture. `bob` is in `devs`. `carol` is in no extra group. The
kernel checks **one** slot only: owner first, then group, then other.

In `notes.md`, draw a 6-row × 3-column table (alice, bob, carol) and write your
prediction for `r`, `w`, and `x` on each row before running anything.

Modes: `m1 640`, `m2 640 (group devs)`, `m3 644`, `m4 600`, `m5-dir 750 + secret
640`, `m6 711` (a copy of `/usr/bin/true`).

## Run

Start the container from the project root:

```bash
./bin/sandbox.sh lab lessons/02-identity-permissions/labs/02-mode-bits
```

Expected: setup prints `Lab directory: /tmp/linux-security-lab/02-02-mode-bits`, the
six modes, then gives you a root shell inside the container. Exit status `0`.

If it fails: `Image ... not found` means run `./bin/sandbox.sh build` once.
`run this inside the container` means you ran `./setup.sh` on the host.

### 1. Read the modes

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/02-02-mode-bits/m*
```

Expected: six lines. Each starts with a mode string such as `-rw-r-----` and the
octal value, then `alice:alice` or `alice:devs`.

What can go wrong: `No such file` means setup did not run. Re-run it from the lab
directory.

### 2. Alice's view

```bash
/tmp/linux-security-lab/02-02-mode-bits/probe.sh alice
```

Expected: a table. Alice is the owner of every file, so her bits decide: `m1` `1 1
0`, `m4` `1 1 0`, `m5` directory traversable and secret readable.

What can go wrong: `runuser: user alice does not exist` means setup did not create
the users; re-run setup.

### 3. Bob's view

```bash
/tmp/linux-security-lab/02-02-mode-bits/probe.sh bob
```

Expected: Bob gets `1 0 0` on `m2` (group `devs`) and `m3` (other), `0 0 0` on
`m1`, `m4`, and `m5` (he cannot traverse `m5-dir`), and `0 0 1` on `m6`.

What can go wrong: if `m2` is `0 0 0`, Bob's group membership did not take effect;
check `id bob` and `getent group devs`.

### 4. Carol's view

```bash
/tmp/linux-security-lab/02-02-mode-bits/probe.sh carol
```

Expected: Carol gets only the "other" bits: `m3` `1 0 0`, `m6` `0 0 1`, everything
else `0 0 0`.

What can go wrong: `m2` `1 0 0` for Carol would mean she is in `devs`; check `id
carol`. Group membership is the usual source of a wrong prediction.

### 5. Why `m5` is blocked

```bash
namei -l /tmp/linux-security-lab/02-02-mode-bits/m5-dir/secret.txt
```

Expected: every component with its mode; `m5-dir` is `drwxr-x--- alice alice`. To
open `secret.txt`, Bob needs `x` on the directory **and** the file's permission.

What can go wrong: `namei` missing is a util-linux problem; use `stat` on each
component instead.

## Observe

Compare the three tables with your prediction. The rule is not "OR the bits
together": the first matching slot wins. Bob in `devs` does **not** get Alice's owner
bits, and Carol does **not** get Bob's group bits.

## Explain it back

1. Why does Bob fail on `m5` even though `secret.txt` is `640`?
2. Why does `m6` let Bob execute the file but not read it?
3. If you added `carol` to `devs`, exactly which cells would change?

## What breaks if I change this?

Predict, then test inside the container:

- `chgrp alice m2-group-read.txt` — what happens to Bob's access, and why?
- `chmod o-r m3-other-read.txt` — which user loses access?
- `chmod 710 m5-dir` — can Bob traverse it now? Can Carol?

## Clean up

```bash
./cleanup.sh
exit
```

Expected: `Removed /tmp/linux-security-lab/02-02-mode-bits`, then the container is
discarded. The users vanish with it.
