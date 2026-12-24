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


 Lab 02 — incomplete

  Correct run evidence:

  - 5 rows in ps -Lf, one PID, NLWP 5, five task dirs, same Tgid, distinct Pid, five identical /maps hashes, pstree braces, kill removed it. Steps 6–10
  are good using PID 179098 / TIDs 179100–179103.

  Wrong / needs correction:

  - Steps 4–5 outputs show PID 154725, not your $P (242205). Those outputs belong to another/stale run — re-run steps 4–5 with the current PID or clearly
   mark that run.
  - Predict Q1: conclusion "5 rows" is right, reasoning wrong. Threads do not get separate PIDs; there is 1 PID and 5 LWPs/TIDs (main + 4 workers).
  - Predict Q2: ls /proc/<pid>/task lists 5 TIDs (one directory per thread), one equal to the PID — not "PIDs of things running".
  - Predict Q3: wrong. Threads share the address space, so they do see each other's writes (needs synchronization); separate processes have separate
  address spaces and do not share variables.
  - Predict Q4: wrong. pstree draws threads in braces: python3(179098)─┬─{python3}(179100)....

  Missing:

  - Re-run/record steps 4–5 with matching $P; record Threads: 5 from /proc/$P/status.
  - Observe summary sentence + thread-vs-process explanation (CHECK #11).
  - Explain-it-back (3 questions).
  - What-breaks (fork instead of threads, thread crash, remove sleep).

  Lab 03 — incomplete

  Correct:

  - strace missing → setup exit 3 → installed → setup success.
  - Step 3 trace and execve count 2.
  - Step 6 pipeline trace proves: clone = 249013 / 249014; [pid 249013] execve("/usr/bin/ls"); [pid 249014] execve("/usr/bin/cat"); wait4 collected
  249014 then 249013; exit 0.

  Wrong / missing:

  - Predict Q1–Q4 are all “I don't know” — answer them:

  1. 2 execve for bash -c 'ls' (bash, then ls); 3 for a pipeline.
  2. clone is done by bash (parent) to create the child; ls itself doesn't need it.
  3. wait4 collects the exit status (or waitid if seen).
  4. Without -f, strace follows only the initial bash process; child [pid N] syscalls/exit disappear, so parent→child mapping can't be shown.

  - Step 5 empty output explanation: single-command bash optimized fork away (replaced itself) — normal; step 6 forces a real child.
  - Step 7: trace.log evidence not recorded — run and record it (use the pipeline version to capture clone/wait4).
  - Observe: record the 3 numbers clearly: clone 249013, matching wait4 249013, execve count 2 (or >=3 pipeline).
  - Explain-it-back (3), What-breaks (drop -f, exec ls, nosuchcmd).

  Lab 04 — incomplete

  Correct:

  - Setup/scenario/template flow; 10 ## sections; no TODO; version 6.12.3 + 6.11.7; “Not bisected” with boundaries; cleanup.

  Wrong / needs correction:

  - Predict Q1 blank — the missing field that stops processing is the affected kernel version range / exact version or commit (per kernel docs: no
  version indication = not processed).
  - Predict Q2 — answer should say No: “latest mainline” is time-dependent, not a stable identifier; maintainers need exact version/commit.
  - Predict Q3 — wrong: a security bug is one that crosses a trust boundary on a correctly configured system (attacker gains capability they shouldn't
  have); not "vulnerability in performance or code".
  - Predict Q4 — wrong: if unsure, send privately to security@kernel.org (and affected maintainers), not public community.
  - Report sections still unfinished:
    - §2 Reproducer: add “as an unprivileged user”, number exact steps (unshare -Ur id).
    - §3 Expected: replace bracket with exact uid=0(root) gid=0(root) groups=0(root) — namespace root, explicitly not host root.
    - §4 Actual: replace bracket with exact uid=65534(nobody) gid=65534(nobody) groups=65534(nobody), dmesg line user: uid 1000 has no mapping in user
  namespace, and exit status 0.
    - §6 Conditions: scenario did give x86_64, Omarchy/Arch, default config — record them instead of "not provided".
    - §8: replace bracket placeholder with "Not proposed." (or a tested patch).
    - §9: give a clear yes/no and name the trust boundary (unprivileged user vs host root; unshare -Ur namespace root is not host root).
    - §10: explicitly name security@kernel.org + subsystem maintainers; say reproducer/exploit details stay private.
  - Missing: Observe (3 answers), Explain-it-back (3), What-breaks (3).

  Break-it (not started)

  - break-it/01-zombie-process — inspect, answer 3 questions, kill parent (not zombie), verify Z gone.
  - break-it/02-thread-count-lie — inspect, answer 3, rewrite count-threads.sh to ps -o nlwp= -p "$pid", verify 5.
  - break-it/03-proc-parser-bug — inspect, answer 3, parse by key awk '/^MemTotal:/ {print $2}', verify 15928 MiB.

  Lesson-level

  - lessons/01-kernel-processes-syscalls/notes.md: whole template still blank (4 Explain-it-back, 3 What-breaks).
  - lessons/01-kernel-processes-syscalls/quiz.md: no answers written yet (5 questions).

  Once Labs 02–04, break-it, lesson notes, and quiz are done, tell me and I'll tick Lesson 01 in PROGRESS.md.
