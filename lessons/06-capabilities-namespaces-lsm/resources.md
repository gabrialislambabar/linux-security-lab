# Resources — Lesson 06

## Readings

1. **capabilities(7)**
   https://man7.org/linux/man-pages/man7/capabilities.7.html
   Read the introduction, the permitted/effective/inheritable sets, and
   `CAP_NET_BIND_SERVICE`. Use the rest as a lookup table.
2. **namespaces(7)**
   https://man7.org/linux/man-pages/man7/namespaces.7.html
   Read the overview table of namespace types and the `CLONE_NEW*` flags.
3. **user_namespaces(7)**
   https://man7.org/linux/man-pages/man7/user_namespaces.7.html
   Read "User and group ID mappings" and the `uid_map` example. This explains why
   UID 0 inside is not root outside.
4. **Linux kernel docs — LSM usage**
   https://docs.kernel.org/admin-guide/LSM/index.html
   Read the list of active modules and the note about `/sys/kernel/security/lsm`.

## Videos

No beginner video for these interfaces was verified. Reading the four man pages above
alongside the labs is more accurate and faster than an unverified video.

## Unverified

Nothing in this lesson depends on an unverified link.
