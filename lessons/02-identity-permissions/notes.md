# Notes — Lesson 02

## Command log

| Command | What it did | What I learned |
|---|---|---|
|  |  |  |

## Explain it back

1. Which UID does the kernel use for a permission check, and when does it differ from
   the real UID?
2. Given `-rw-r----- alice devs file`, who can read it, and in which order does the
   kernel check owner/group/other?
3. Why does `umask 077` produce `600` for a file but `700` for a directory?
4. What does the sticky bit prevent, and why does `/tmp` need it?
5. Why is setuid on a shell script ineffective on Linux?

## What breaks if I change this?

Write your prediction before testing. Example: "If I remove the execute bit from a
directory, I can still read a file inside it by name — true or false, and why?"
