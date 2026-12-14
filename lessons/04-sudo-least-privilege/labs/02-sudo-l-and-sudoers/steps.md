# Lab 02 — One rule, one command

**Tier:** 2 · **Time:** 30 min · **Outcome:** write a minimal sudoers rule with `visudo` and validate it.

## Predict

Before editing, write in `notes.md`:

1. What exact command line will the rule allow?
2. What should happen if alice runs `sudo /usr/bin/id -u`? (The rule names the path
   and arguments; an extra argument changes the command.)
3. Why is a rule for `/usr/bin/id` safer than `ALL`?

## Run

Start the container:

```bash
./bin/sandbox.sh lab lessons/04-sudo-least-privilege/labs/02-sudo-l-and-sudoers
```

Expected: `Lab directory: /tmp/linux-security-lab/04-02-sudoers`, then a root shell.
Exit `0`.

If it fails: `Image ... not found` means run `./bin/sandbox.sh build` once.

### 1. Open the policy safely

```bash
visudo -f /etc/sudoers.d/90-lab
```

Expected: your editor opens a new file with a warning that it does not exist. Add
exactly this line, save, and exit:

```text
alice ALL=(root) NOPASSWD: /usr/bin/id
```

What can go wrong: if `visudo` refuses to save, read the syntax error. Do not edit
`/etc/sudoers` directly. If sudo becomes unusable, remove the bad file as root:
`rm -f /etc/sudoers.d/90-lab`.

### 2. Validate without running

```bash
visudo -cf /etc/sudoers.d/90-lab
```

Expected: `/etc/sudoers.d/90-lab: parsed OK`. Exit `0`.

What can go wrong: `syntax error` means the line is malformed; reopen with `visudo`.

### 3. The allowed command

```bash
runuser -u alice -- sudo -n /usr/bin/id
```

Expected: `uid=0(root) gid=0(root) groups=0(root)`. Alice ran `id` as root without a
password because of the rule. Exit `0`.

What can go wrong: `a password is required` means `NOPASSWD` is missing or
misspelled. `not allowed` means the path is different (check `command -v id`).

### 4. The denied command

```bash
runuser -u alice -- sudo -n /usr/bin/whoami; echo "exit=$?"
```

Expected: `Sorry, user alice is not allowed to execute '/usr/bin/whoami' ...`, then
`exit=1`. The rule did not grant it.

What can go wrong: if it prints `root`, your rule was broader than the one above
(for example `ALL`). Reopen and tighten it.

### 5. Read it back

```bash
sudo -l -U alice
```

Expected: the matching rule, with `NOPASSWD: /usr/bin/id` and nothing else.

What can go wrong: `sudo -l -U` needs root; you are root in the container.

## Observe

The rule matches a **command path plus arguments**. `id` and `id -u` are different
command lines. `NOPASSWD` is what made `sudo -n` work; without it, `-n` fails rather
than prompting.

## Explain it back

1. What are the four fields of the rule?
2. Why does `sudo -n` fail when the rule lacks `NOPASSWD`?
3. Why is naming `/usr/bin/id` safer than naming `id` or `ALL`?

## What breaks if I change this?

Predict, then test only inside the container:

- Change the rule to `/usr/bin/id -u`. Does `sudo /usr/bin/id` still work? Does
  `sudo /usr/bin/id -u` work?
- Remove `NOPASSWD:`. What does `sudo -n /usr/bin/id` do now?
- Add a second rule for `/usr/bin/whoami`. Is that still least privilege for this
  task?

## Clean up

```bash
rm -f /etc/sudoers.d/90-lab
./cleanup.sh
exit
```

Expected: the policy file is gone, the lab directory removed, and the container is
discarded.
