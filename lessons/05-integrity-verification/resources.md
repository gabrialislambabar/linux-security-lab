# Resources — Lesson 05

## Readings

1. **Linux kernel docs — LSM usage**
   https://docs.kernel.org/admin-guide/LSM/index.html
   Read the introduction and the integrity note at the end. It explains that IMA and
   EVM are LSMs and where they sit in the check order.
2. **Arch Wiki — File permissions and attributes**
   https://wiki.archlinux.org/title/File_permissions_and_attributes
   Read the file-attributes section (immutable/append-only) and note that attributes
   are not a hash baseline.
3. Local man pages: `man 1 sha256sum`, `man 8 pacman` (the `-Qkk` section).

## Videos

1. **Mimi Zohar — My Life as a Linux Kernel Developer and Maintainer** (Linux
   Foundation webinar)
   https://www.linuxfoundation.org/webinars/my-life-as-a-linux-kernel-developer-and-maintainer-with-mimi-zohar
   Watch the introduction and the integrity-subsystem discussion. She maintains IMA
   and EVM, so this is the primary source for why measurement and appraisal exist.
   It is a talk, not a tutorial; watch it after lab 04.

## Unverified

None. All links above were checked.
