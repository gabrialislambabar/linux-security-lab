# Resources — Lesson 02

## Readings

1. **Arch Wiki — File permissions and attributes**
   https://wiki.archlinux.org/title/File_permissions_and_attributes
   Read the permission and `chmod` sections first. It is the reference the labs use
   for mode strings, special bits, and ACL basics.
2. **Arch Wiki — Users and groups**
   https://wiki.archlinux.org/title/Users_and_groups
   Read "Permissions and ownership" and the group list. It explains why `wheel`,
   `adm`, and `systemd-journal` exist.
3. **Linux kernel docs — Credentials in Linux**
   https://docs.kernel.org/security/credentials.html
   Skim only the first screen. It shows that UID/GID checks live in a `struct cred`,
   which is why real and effective IDs can differ.

## Videos

No beginner video was verified for this lesson, so none is listed. The two readings
plus the lab are enough; a wrong video costs more time than it saves.

## Practice

- **OverTheWire Bandit** — https://overthewire.org/wargames/bandit/
  Optional. Levels 0–10 use `ls`, `find`, and file properties. It runs over SSH, so
  nothing on your machine changes.
