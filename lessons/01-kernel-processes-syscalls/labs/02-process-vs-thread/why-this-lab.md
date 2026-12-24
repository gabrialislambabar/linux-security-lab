Why this lab matters

  Lab 02 is teaching you to read the kernel’s own process/thread evidence instead of guessing:

  - A process has a PID, an address space, and may contain multiple threads.
  - Each thread has a TID/LWP, but all threads in one process share the same PID and memory map.
  - /proc/<pid>/task lists the thread IDs; /proc/<pid>/task/*/status shows Tgid vs Pid.
  - NLWP is the thread count; kill PID stops the whole thread group.

  Practical uses later:

  - Debugging a slow or high-CPU service: ps -Lf -p PID, top -H or per-thread ps tells you which thread is busy; Java, Chromium, Electron, databases
  commonly have dozens of threads.
  - Incident response/security: inspect a suspicious process’s threads and memory maps; check for thread injection, runaway worker pools, or a process
  holding files; know which PID to kill without leaving orphan threads.
  - Containers/Kubernetes: an application can hit a thread limit or report NLWP issues; PID namespaces mean the same PID/PPID reasoning applies inside
  containers.
  - Performance and capacity: thread count, per-thread CPU, and shared address space explain memory/CPU behavior and why some processes share memory.
  - Process supervision: understanding PPID, pstree, and process groups lets you find parent/child workers and stop the right tree.
  - Concurrency reasoning: shared variables/races only show up because threads share memory; separate processes do not, which is why os.fork() behaves
  differently from threads.

  You don’t need to memorize every command; the reusable skill is “know the kernel object (process, thread, task, PID, LWP), then pick the narrowest tool
   that shows it.”
