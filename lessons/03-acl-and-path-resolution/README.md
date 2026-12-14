# Lesson 03 — ACLs and path resolution

## Goal

An ACL lets you give one extra person access to one file without touching the file's
group or "other" permissions. This lesson teaches you to read that list, predict what
the kernel will actually allow (the mask decides), and find the parent directory that
blocks a path even when the file's own mode looks fine.

## Words you need first

- **ACL (Access Control List).** A list attached to a file that grants rights to
  specific users or groups, on top of the owner/group/other slots. Stored as an
  extended attribute (`security.*`/`system.posix_acl_access`), not in the inode mode.
- **ACL entry.** One line in that list, e.g. `user:alice:rw-`. Three kinds matter here:
  **owner entry** (`user::`), **named user entry** (`user:alice:`), and **named group
  entry** (`group:devs:`).
- **Mask.** A ceiling on the rights of every named entry *and* of the owning group.
  The kernel stores it in the file's group permission bits, which is why `ls -l` shows
  something different from the real group permissions.
- **Effective rights.** What a named user can actually do = what was granted, cut down
  to the mask. `getfacl` prints it after `#effective:`.
- **Default ACL.** An ACL on a *directory* that new files and subdirectories inherit.
  Shown as `default:` lines. It is a template, not a permission on the directory.
- **Path resolution.** The kernel walks a path one component at a time. Every
  directory in the path must be *searchable* (the `x` bit) for the user doing the walk.
- **Searchable (traverse).** Directory `x` means "you may pass through and reach names
  you already know". Read (`r`) only means "you may list the names".
- **`namei -l`.** A tool that prints each component of a path with its permissions, so
  you can see which one stops the walk.

## What you will be able to do

1. Read `getfacl` output and explain the mask and the effective rights it produces.
2. Grant the minimum ACL to one extra user without changing group or other access.
3. Use `namei -l` to find the first parent directory that blocks access, and fix it
   with the smallest `chmod`.
4. Explain how a narrow mask silently cancels a grant you thought you gave.

## Order of work

1. [labs/01-getfacl-read](labs/01-getfacl-read/steps.md) — read an ACL, predict the
   effective rights, then check them as the named user.
2. [labs/02-setfacl-minimum](labs/02-setfacl-minimum/steps.md) — give alice exactly
   `r--` on one file and prove bob still cannot read it.
3. [labs/03-namei-blocker](labs/03-namei-blocker/steps.md) — one missing `x` in the
   middle of a path, found with `namei -l`.
4. [break-it](break-it/) — three broken setups to diagnose before you read the
   expected end state: `01-acl-too-wide`, `02-parent-blocks`, `03-mask-surprise`.

## Safety tier

| Part | Tier | Why |
|---|---|---|
| labs/01, labs/02 | 2 (rootless container) | An ACL for `alice` needs a real second user and real ownership. The container gives you a namespaced root where `useradd`/`setfacl`/`runuser` are safe and disposable. |
| labs/03 | 1 (host `/tmp`) | Path resolution only needs directories you own under `/tmp/linux-security-lab`. |
| break-it | 2 (rootless container) | Same reason as labs/01–02: named users, owned by root. |

Nothing in this lesson touches host users, host ownership, or host ACLs.

## Before you start

```bash
cd ~/Projects/kernel-practice/linux-security-lab
./bin/preflight.sh
```

Preflight is read-only. You want `[ok] getfacl`, `[ok] namei`, and a line saying
`Tier 2 available`.

Build the container image once (it installs `acl` **inside the image**):

```bash
./bin/sandbox.sh build
```

Then start a lab (this mounts the project read-only at `/lab`, runs the lab's
`setup.sh` as the container's root, and leaves you in a shell):

```bash
./bin/sandbox.sh lab lessons/03-acl-and-path-resolution/labs/01-getfacl-read
```

Every Tier 2 lab in this lesson starts the same way, with that lab's directory.

## When you are done

Tick the Lesson 03 boxes in `PROGRESS.md` — and only after you can explain the mask
and the traversal rule without notes. `break-it/03-mask-surprise` is one of those
boxes, so do not skip the break-it cases.
