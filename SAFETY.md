# Safety Rules

These rules are not suggestions. If a lab cannot run without breaking one, the lab
stops and tells you why.

## Never on the host

- `chown` to another user or `chmod` outside `/tmp/linux-security-lab`.
- Editing `/etc/sudoers` or `/etc/sudoers.d/*` directly. Practice uses
  `visudo -f` inside the container. Never `echo >> /etc/sudoers`.
- `useradd`, `userdel`, `usermod`, `groupadd`, `gpasswd` on real accounts.
- `setcap` on system binaries (or anything outside the lab).
- Editing, enabling, or disabling systemd **system** units.
- Loading, disabling, or enforcing AppArmor/SELinux profiles.
- Enabling IMA appraisal or touching `/sys/kernel/security/ima` in write mode.
- `rm -rf` on anything that is not printed by `echo "$LAB_ROOT"` first.

## Allowed on the host (read-only)

`uname`, `lscpu`, `lsmem`, `ps`, `pstree`, `cat /proc/...`, `id`, `groups`,
`ls -l`, `stat`, `getfacl`, `namei -l`, `sudo -l`, `getcap`, `capsh --print`,
`lsns`, `systemctl status`, `systemctl --user status`, `journalctl`,
`journalctl --user`, `ss`, `ip addr`, `ip route`, `free`, `vmstat`, `df`,
`du`, `top`, `ps aux`, `sha256sum`, `pacman -Qkk`, `ssh-keygen -Y verify`.

Read-only inspection is how you build intuition. It is safe.

## The three sandboxes

### 1. `/tmp` (Tier 1)

Used by: permission bits, umask, sticky/setgid, ACL reading, hashes, Bash.

- Lab root is always `/tmp/linux-security-lab/<lesson>-<lab>`.
- `bin/lib.sh` refuses to create or delete anything outside that root.
- You own every file, so `chown` is mostly `chown "$USER"` (a no-op) and `chmod`
  is harmless.
- Cleanup removes the lab directory. It does not touch your home.

### 2. Rootless container (Tier 2)

Used by: multiple users, real ownership, ACLs for another user, sudoers,
setuid/setgid across users, capabilities, dedicated service users, capstone.

```bash
./bin/sandbox.sh build          # once; image only
./bin/sandbox.sh shell          # disposable shell, project mounted at /lab
```

- `--rm`, no privileged mode, no host PID/network namespaces.
- The only host path mounted is this project directory.
- Root inside the container is a namespaced UID, not your host root.
- `sudo` inside is real sudo, but only over the container's own files.
- If the container is removed, everything done inside it is gone.

### 3. User systemd (Tier 3)

Used by: service and performance labs.

- Only `systemctl --user` and `systemd-run --user`.
- Transient units end when the lab ends; `cleanup.sh` stops and resets them.
- The only files allowed outside `/tmp` are `~/.config/systemd/user/lab-*.service`,
  created by a Tier 3 setup and deleted by its cleanup. Nothing else in your home
  is touched.
- No `systemctl` (system), no `--system`, no sudo.

### 4. VM (Tier 4, optional)

Only place where MAC enforcement and IMA appraisal may be turned on. See
`vm/README.md`. Nothing downloads or starts a VM automatically.

## Why sudoers is special

A syntax error in `/etc/sudoers` can lock you out of administration. `visudo`
locks the file, edits a temporary copy, checks syntax, and only then replaces the
real file. Inside the container a broken file is recoverable with
`podman exec -u 0 ...`; on the host it is not. That is why this lab never opens the
host file.

## If something goes wrong

1. Stop. Do not run another command to "fix" it.
2. Run the lab's `cleanup.sh`.
3. Check what exists: `ls -la /tmp/linux-security-lab`.
4. If a container is stuck: `podman ps -a` then
   `podman rm -f linux-sec-lab` (only that container).
5. If you ever think a host file changed, compare before/after with
   `stat` and `sha256sum`; do not "restore" by guessing.

## Command audit

Every setup script prints the paths it creates. Every privileged command carries a
comment saying where it runs. You can audit all of them without running anything:

```bash
grep -rnE 'sudo|chown|chmod|setcap|useradd|visudo|systemctl|podman|docker' \
  lessons capstone bin --include='*.sh'
```
