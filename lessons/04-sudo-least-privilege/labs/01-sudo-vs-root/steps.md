# Lab 01 — sudo vs root

**Tier:** 0 · **Time:** 15 min · **Outcome:** explain sudo vs root and read `sudo -l`.

## Predict

Write in `notes.md`:

1. After `sudo command` finishes, are you still root? What about after `sudo -i`?
2. Where does sudo record what it ran?
3. If an account has `ALL=(ALL) ALL`, what is the practical difference from being
   root?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/04-01-sudo-vs-root` and a
`policy-sheet.md`. Exit `0`.

If it fails: `run this as your normal user` means you are root; exit that shell.

### 2. Read your policy

```bash
sudo -l
```

Expected: a `User ... may run the following commands` block, then lines like
`(ALL : ALL) ALL` or `(root) NOPASSWD: /usr/bin/pacman`. It may ask for your password.

What can go wrong: `sudo: a password is required` means this terminal cannot prompt
(rare). Run it in an interactive terminal. `Sorry, user ... may not run sudo` means
you are not in the policy; record that and use the container for the rest of the
lesson.

### 3. Interpret one line

```bash
sudo -l | sed -n '/may run/,$p'
```

Expected: the same policy, without the header. Pick one line and fill the sheet:
who may run what, as which user, and whether a password is required.

What can go wrong: aliases (`%wheel`, `User_Alias`) need a lookup in
`/etc/sudoers`; if you cannot read it, say "alias, not expanded" and move on.

## Observe

`sudo -l` describes policy; it does not prove a command will succeed. The rule is
matched against **the exact command path and arguments** after sudo resolves them.
A rule for `/usr/bin/id` does not allow `/usr/bin/whoami`.

## Explain it back

1. Why is sudo described as "temporary, per-command elevation"?
2. What does `NOPASSWD` remove, and what risk does that create?
3. Why is `sudo -i` closer to "logging in as root" than `sudo command`?

## What breaks if I change this?

Predict only; do not edit host policy:

- If you removed `%wheel` from the sudoers rule, would an existing `sudo` session
  keep working? Would a new one?
- If a rule allowed `/usr/bin/systemctl restart app` without arguments, could a user
  restart a different service by adding arguments? (No — but a wildcard might.)

## Clean up

```bash
./cleanup.sh
```

Expected: removed scratch directory. No policy was changed.
