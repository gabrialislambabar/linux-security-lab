# Resources — Lesson 01

Read or watch one thing, then come back and do the lab. Each item says why it is here.

## Videos

No verified video link is available for this lesson. The authoring spec for this project
names a Paul E. McKenney webinar, but no title, date, or URL for it is recorded in this
repository, so nothing is linked here — a wrong link with a confident title is worse than no
link. See `## Unverified` below.

## Readings

- **Operating Systems: Three Easy Pieces — chapters 4–6 (Processes, Process API, Direct
  Execution) and 26–27 (Concurrency and Threads, Thread API).**
  <https://pages.cs.wisc.edu/~remzi/OSTEP/>
  Free, and written for exactly the question lab 02 asks: what is shared between threads and
  what is a process's own. Chapters 4–6 are what `fork`/`execve`/`wait` mean; chapters 26–27
  are why `ps -Lf` shows one PID and five LWPs.

- **The Linux kernel documentation — "Security bugs".**
  <https://docs.kernel.org/process/security-bugs.html>
  The list of fields a maintainer requires (affected version range, description, reproducer,
  conditions) is the rubric for lab 04. Read the "Preparing your report" section before you
  write your report, not after.

## Unverified

- **"McKenney webinar"** as named in `.build/SPEC.md`. No title, speaker page, date, or URL
  is recorded in this repository, and I did not verify one. If you find a candidate, check
  the speaker, the date, and that it is about kernel process or RCU internals before
  trusting it. Do not treat the absence of this video as a gap: the OSTEP chapters above
  cover the same ground.
