# Case 04 — private home directory too open

**Path:** `/tmp/linux-security-lab/02-break-it/04-home-dir-too-open/home`

The private key inside is already `600`, but the directory that contains it is
world-writable. The key's own mode is not the only access control here.

## Inspect first

```bash
stat -c '%A %a %U:%G %n' /tmp/linux-security-lab/02-break-it/04-home-dir-too-open/home /tmp/linux-security-lab/02-break-it/04-home-dir-too-open/home/.ssh /tmp/linux-security-lab/02-break-it/04-home-dir-too-open/home/.ssh/id_ed25519
```

## Answer before fixing

1. Why is `777` on a home directory dangerous even when every file inside is `600`?
2. What can an attacker do to the key file if they can write the directory?
3. What is the minimum mode for a private home directory, and why is execute needed?

## Fix and verify

Change the home directory mode only. The `.ssh` directory and the key are already
correct; do not "fix" them with broader modes.

<details><summary>Reveal the expected end state</summary>

`drwx------ 700` for the home directory: `chmod 700 home`. The owner needs `rwx`
(execute lets them enter the directory); group and other get nothing. Deleting and
replacing the key is the attack the mode prevents.

</details>
