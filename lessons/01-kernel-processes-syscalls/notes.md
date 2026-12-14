# Notes — Lesson 01

## Command log

| Command | What it did | What I learned |
|---|---|---|
|  |  |  |

## Explain it back

1. Which of the values on your inventory sheet came from the hardware, and which did the
   kernel compute? Name one of each and say why the two differ.
2. In lab 02 you saw five rows in `ps -Lf` with one PID and five different LWPs. Which
   column identifies the process and which identifies the thread? Why did `sha256sum
   /proc/<pid>/task/*/maps` print the same hash five times?
3. In lab 03, which syscall created the child that ran `ls`, and which syscall collected its
   exit status? Quote the two lines that prove the parent→child relationship.
4. In your own words: what does a kernel maintainer need before they can act on your report,
   and what happens to a report that is missing it?

## What breaks if I change this?

Write your prediction first, then test it in a throwaway directory under `/tmp` — never on a
file you care about.

- What happens to the trace in lab 03 if you drop `-f` from the `strace` command? Which
  lines disappear, and why can you no longer map parent to child?
- What happens in lab 02 if the Python script uses `os.fork()` instead of threads? Does
  `ps -Lf` show one PID or several, and what does that tell you about shared memory?
- What happens to the zombie in `break-it/01-zombie-process` if you `kill -9` the child?
  (Look up what a zombie is before you guess.)
