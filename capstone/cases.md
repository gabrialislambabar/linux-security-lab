# Case categories and risk language

The generator picks 7 paths from a pool. Do not look for a fixed answer here; use
these categories to reason about whatever you find.

## 1. Wrong owner

**Looks like:** `root:root` on a user's key, or a service's files owned by a user
who no longer runs the service.

**Risk:** the wrong user can read, replace, or execute the file. A private key owned
by root but readable by others leaks the key; a deploy script owned by root but
writable by a service lets that service become root.

**Minimum fix:** `chown correct-user:correct-group path`. Do not recurse unless
every file in the tree has the same required owner.

## 2. Mode too broad

**Looks like:** `644` on a private key or secret, `666` on an archive, `777` on an
upload or log directory.

**Risk:** group/other read leaks data; group/other write lets another account
replace content that a privileged process will later use.

**Minimum fix:** remove only the extra bits. A secret needs `600`; a service config
shared with its group needs `640`; a directory the service traverses and lists needs
`750`. Do not jump to `600` for a group config: the service group would break.

## 3. Missing sticky bit

**Looks like:** a shared, world-writable directory with mode `777` instead of
`1777`.

**Risk:** any user can delete or rename another user's files, even though they
cannot write them.

**Minimum fix:** `chmod +t dir` (giving `1777`), not a change of ownership.

## 4. Setuid where it is not needed

**Looks like:** a script or helper with mode `4755`.

**Risk:** setuid on a shell script is ignored by Linux, so it gives a false sense of
security; setuid on a real binary runs with the owner's UID and is a direct
privilege-escalation target.

**Minimum fix:** `chmod u-s path`, then give the specific capability or service
user the program actually needs. Do not leave setuid on "just in case".

## 5. Wrong group

**Looks like:** a shared drop owned by `root:root` instead of `root:shared`, or a
service file in the wrong group.

**Risk:** the intended team cannot use it, so someone "fixes" it by making it
world-writable. That is how the next bug starts.

**Minimum fix:** `chgrp correct-group path` and, for shared directories, consider
`chmod g+s` so new files inherit the group.

## 6. ACL too wide (or mask too wide)

**Looks like:** `user:bob:rw-` on a report that bob only needs to read, or a
`mask::rw-` that keeps a read-only grant effectively writable.

**Risk:** an extra named user can modify data; an ACL survives a later `chmod`
review, so it is easy to miss.

**Minimum fix:** set the named entry, the group entry, and the mask together:

```bash
setfacl -m u:bob:r--,g::r--,m::r-- path
```

On a file that already has an ACL, `chmod` changes the **mask**, not the group entry,
and `setfacl -m u:bob:r--` recalculates the mask from the group entry. If the planted
group entry is `rw-`, the result can still be `660`. Set all three so the mode really
is `640`. Do not remove the ACL unless nobody needs the grant.

## 7. World-writable file

**Looks like:** any regular file with the `002` bit set.

**Risk:** another local user can change what a service executes or reads.

**Minimum fix:** `chmod o-w path`. This is almost never legitimately needed on a
file.

## Explanation template

For each case:

```markdown
### Case C3 — /tmp/capstone/srv/app/upload

- What I found: directory owned by root:root, mode 777.
- Who can abuse it: any local user.
- Concrete risk: anyone can drop or replace a file that the service later executes.
- Minimum fix: chown svcapp:svcapp, chmod 750.
- Why not more: the service needs owner rwx and group r-x; nobody else needs access.
- Verification: stat -c '%U:%G %a' shows svcapp:svcapp 750.
```

A good explanation names **who** gains access and **what** that access lets them do.
"The permissions are wrong" is not an explanation.
