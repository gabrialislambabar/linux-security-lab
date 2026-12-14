# Quiz — Lesson 03

Answer from memory first, then open the answers.

1. A file is mode `0600`. You run `setfacl -m u:alice:r-- file`. What do the group
   slot of `ls -l` and the `stat -c %a` value show afterwards, and why?
2. `getfacl` prints `user:alice:rwx	#effective:r--`. Who limited alice, and what is
   the smallest command that lets alice write without granting anything to anyone else?
3. Which two kinds of ACL entries does the mask cap?
4. `cat /srv/app/data/secret.txt` says `Permission denied` and the file's own mode is
   `-rw-r--r--`. Which check actually failed, and which single command names the
   component responsible?
5. In a directory, which permission bit lets a user reach a file *inside* it, and
   which bit lets them *list* its names? Give the minimum mode that allows reaching
   but not listing, for "other".

## Answers

<details><summary>Show answers</summary>

1. The group slot shows `r--` and `stat -c %a` prints `640`. Adding a named user entry
   creates a mask; `setfacl` sets the mask to the union of the granting entries, here
   `r--`. POSIX ACLs store the mask in the group permission bits, so `0600` becomes
   `0640` even though the *real* group entry `group::` is still `---`. The `+` at the
   end of `ls -l` marks "this file has an ACL".
2. The mask limited her: alice was granted `rwx`, but `mask::r--` caps every named entry
   at read. Smallest fix: `setfacl -m u:alice:rw- file`, which also recomputes the mask
   to `rw-` without touching group or other. `chmod 666` would be wrong: it gives away
   access to the whole world.
3. Every named user entry, every named group entry — and the owning group entry
   (`group::`). The owner entry (`user::`) and `other::` are never capped by the mask.
4. The search (`x`) permission on a parent directory, not the read permission on the
   file. Without `x` on every component before the file, the kernel cannot even reach
   the file's inode, so the file's mode never gets consulted. `namei -l /srv/app/data/secret.txt`
   names the blocking component (its line ends with `- Permission denied`).
5. `x` lets a user traverse, `r` lets them list. Minimum for "other": `--x`, so mode
   `0711` (directory owner `rwx`, others execute only). `0755` also allows listing.

</details>
