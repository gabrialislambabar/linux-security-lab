# Quiz — Lesson 02

Answer without running commands, then check the bottom.

1. A file is `-rw-r----- alice devs report`. Bob is in `devs`; Carol is not. Who can
   read the file, and who can write it?
2. What is the octal mode for `rwxr-x---`?
3. With `umask 027`, what mode does a newly created file get? A newly created
   directory?
4. What does `chmod 4755 tool` add, and why is it dangerous on a root-owned binary?
5. A directory is `drwxrwxrwt`. What does the final `t` prevent?

## Answers

<details><summary>Show answers</summary>

1. Alice can read and write; Bob can read through the group slot; Carol gets
   nothing because "other" is `---`. Only Alice can write.
2. `750`: owner `rwx` = 7, group `r-x` = 5, other `---` = 0.
3. File `640` (`666` minus `027`), directory `750` (`777` minus `027`).
4. The setuid bit: the program runs with the file owner's UID. On a root-owned
   binary, any user who can execute it runs code with root's identity; a bug in that
   program becomes a privilege escalation.
5. The sticky bit: in a world-writable directory, only a file's owner (or root) may
   delete or rename that file, even though everyone can create files there.

</details>
