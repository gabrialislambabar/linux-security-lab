# Case 03 — `User=root` in a user unit

**Unit:** `~/.config/systemd/user/lab-user.service`

## Inspect first

```bash
cat ~/.config/systemd/user/lab-user.service
systemctl --user start lab-user
systemctl --user status lab-user --no-pager
journalctl --user -u lab-user -b --no-pager | tail -5
```

## Answer before fixing

1. Which UID does a user unit run as by default?
2. Can your user manager switch a unit to root? Why or why not?
3. If the service truly needs root, where does the unit belong: your user manager or
   the system manager?

## Fix and verify

Remove `User=root` from the user unit, reload, and start it. The unit then runs as
you. State explicitly what you would do differently if root were genuinely required.

<details><summary>Reveal the expected end state</summary>

The line `User=root` is removed (or the unit is moved to a system unit, which would
require root and is out of scope for this host lab). The user unit starts as your
UID. A user manager cannot elevate to root; trying to is a policy/credential failure,
not a bug in systemd.

</details>
