# Lab 03 — Predict permissions from `umask`

**Tier:** 1 · **Time:** 20 min · **Outcome:** predict new-file permissions from `umask` and choose a safe umask.

## Predict

A new file starts at `666`; a new directory starts at `777`. `umask` removes bits.
Fill `predictions.md` for umasks `022`, `077`, `027`, and `000` **before** running
the tests.

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/02-03-umask-defaults`, your
current umask (usually `0022`), and a `predictions.md` file.

If it fails: `run this as your normal user` means you are root.

### 2. Current umask

```bash
umask
```

Expected: four octal digits, commonly `0022`. The leading zero is conventional.

What can go wrong: `0022` and `022` mean the same thing. Write whichever your shell
prints.

### 3. umask 022

```bash
(umask 022; touch f-022; mkdir d-022; stat -c '%a %n' f-022 d-022)
```

Expected: `644 f-022` and `755 d-022`.

What can go wrong: the parentheses matter. Without them, you change the umask for
the rest of your shell session.

### 4. umask 077

```bash
(umask 077; touch f-077; mkdir d-077; stat -c '%a %n' f-077 d-077)
```

Expected: `600 f-077` and `700 d-077`.

What can go wrong: if you see `666`/`777`, the `umask` command did not run in the
same subshell. Keep the whole sequence in one `( ... )`.

### 5. umask 027

```bash
(umask 027; touch f-027; mkdir d-027; stat -c '%a %n' f-027 d-027)
```

Expected: `640 f-027` and `750 d-027`.

What can go wrong: `027` removes group write and all "other" bits. If you predicted
`650`, you removed the wrong group bit: `7 - 2 = 5` for the group digit, so `750`.

### 6. The dangerous case

```bash
(umask 000; touch f-000; mkdir d-000; stat -c '%a %n' f-000 d-000)
```

Expected: `666 f-000` and `777 d-000`. This is why the default is not `000`.

What can go wrong: nothing — it should look alarming.

## Observe

Compare with `predictions.md`. The shell's umask affects only files **you** create
from that shell. It does not change existing files and does not override an explicit
`chmod`.

## Explain it back

1. Why is a new file `666 & ~umask` rather than `777 & ~umask`?
2. Which umask would you choose for a directory of private SSH keys, and why?
3. A program writes a file with `open(..., 0666)`. Does your umask 077 stop it from
   being world-writable? Explain.

## What breaks if I change this?

Predict, then check:

- `umask 077` for a shared project directory: which teammate loses access?
- `umask 002` with a per-user primary group: what does the group get, and is that
  what you want?
- Why can a service still create a `640` file when the invoking user's umask is
  `022`? (Hint: the program can call `chmod` or pass an explicit mode.)

## Clean up

```bash
./cleanup.sh
```

Expected: `Removed /tmp/linux-security-lab/02-03-umask-defaults`. Your shell's umask
was never changed because every test used a subshell.
