# Glossary

Terms are defined here once and again the first time they appear in a lesson.
Plain words first, precision second.

**ACL (Access Control List).** An extra list attached to a file that grants rights
to specific users or groups, beyond the three owner/group/other slots.

**Capability.** A split-up piece of root's power. Instead of "is this process
root?", the kernel asks "does it hold `CAP_NET_BIND_SERVICE`?" A program can hold
one small power without holding all of root.

**cgroup (control group).** A kernel feature that groups processes and limits what
they may use: CPU, memory, I/O, number of processes.

**DAC (Discretionary Access Control).** The normal Unix permission model: the file's
owner decides who gets access. "Discretionary" means the owner has discretion.

**Effective UID (EUID).** The user ID the kernel uses for permission checks right
now. It can differ from your real UID when a setuid program is running.

**Hash.** A fixed-length fingerprint of file contents. Change one byte and the hash
changes, which is how integrity checking works.

**IMA (Integrity Measurement Architecture).** A kernel subsystem that measures
(hashes) files before they are executed or read, and can appraise them against a
known-good value. Measurement records evidence; appraisal enforces.

**EVM (Extended Verification Module).** Protects a file's security metadata (such
as extended attributes) with a cryptographic signature or HMAC.

**LSM (Linux Security Module).** A kernel framework that lets a security module
make additional access decisions after the normal permission check. AppArmor,
SELinux, Smack, Landlock, and Yama are LSMs.

**MAC (Mandatory Access Control).** A policy set by an administrator that even the
file owner cannot override. AppArmor and SELinux are MAC systems.

**Mask (ACL mask).** The maximum rights any named ACL entry or the owning group may
have. A named user can be granted `rwx` but still be limited by the mask.

**Namespace.** A kernel feature that gives a process its own view of a global
resource: processes (PID), mounts, network, hostname (UTS), users (user), and more.

**Process.** A running program with its own address space, file descriptors, and
credentials. Created with `fork`/`clone`, replaced with `execve`.

**Root (UID 0).** The account the kernel treats as privileged. Root bypasses many
(not all) permission checks and holds capabilities.

**Setuid bit.** A permission bit on an executable that makes it run with the file
owner's UID instead of the caller's. Root-owned setuid programs are high-risk.

**Setgid bit.** On a file: run with the file's group. On a directory: new files
inherit the directory's group. Useful for shared folders.

**Sticky bit.** On a directory: only a file's owner (or root) may delete or rename
it, even if the directory is world-writable. `/tmp` uses it.

**sudo.** A program that runs one command as another user (usually root) after
checking a policy in `/etc/sudoers`, and logs the command. Different from being
root because the elevation is per command and auditable.

**Syscall (system call).** The controlled entry point from user space into the
kernel: `openat`, `read`, `write`, `execve`, `clone`, and so on.

**Thread.** A schedulable execution unit inside a process. Threads share the
process's memory and file descriptors but have their own stack and registers.

**Umask.** A bitmask subtracted from default permissions when a file or directory
is created. `umask 022` gives new files `644` and directories `755`.

**User namespace.** A namespace that maps UIDs inside it to different UIDs outside.
`unshare -Ur` maps your UID to 0 inside, so you appear as root there without being
root outside.
