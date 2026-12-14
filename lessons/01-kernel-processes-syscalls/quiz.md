# Quiz — Lesson 01

Answer from memory first. Then check the lab that proves it.

1. `uname -r` and `lscpu` both describe this machine. Which of the two values is read from
   the hardware and which is reported by the kernel?
2. A process has four threads. How many PIDs and how many TIDs exist, and what does
   `/proc/<pid>/status` show in `Threads:`?
3. Your shell runs `ls`. Name the two syscalls involved, in order, and say which one keeps
   the same PID.
4. A process shows state `Z` in `ps`. Is it consuming CPU? Can you kill it? What ends it?
5. A bug report says: "The kernel is broken, latest mainline, it crashed once, I did not keep
   the log." Name the three things missing that make it unactionable.

## Answers

<details><summary>Show answers</summary>

1. The **CPU model** (`Model name` in `lscpu`) is read from the processor itself via the
   CPUID instruction — that is hardware. The **kernel release** (`uname -r`, and the same
   string in the third field of `/proc/version`) is a string the running kernel reports about
   itself. `CPU max MHz` is hardware/firmware; `cpu MHz` in `/proc/cpuinfo` is computed by the
   kernel right now, which is why it changes between two reads.
2. **One PID** and **five TIDs**: each of the four threads plus the main thread. They all
   share the PID (the *thread group ID*, `Tgid`), and each has its own `Pid` as seen inside
   `/proc/<pid>/task/<tid>/status`. `Threads:` reports `5`.
3. `clone` (which creates the child — `fork` is a special case of it) and then `execve`
   (which loads `ls` into that child). The **child** keeps its own PID through `execve`; the
   parent's PID is unchanged by either call.
4. A `Z` (zombie) is already dead: it uses no CPU and holds no memory, only a PID slot and an
   exit status. `kill` cannot affect it. It disappears when its parent calls `wait`/`wait4`
   and collects the status, or when the parent itself dies and `init` reaps it.
5. The **exact affected version or commit** ("latest mainline" is explicitly not acceptable),
   the **reproducer** (steps that trigger it, with a way to confirm it happens), and the
   **observed evidence** (the description, message, or trace showing the actual behaviour
   versus the expected one). A public report must also not contain the reproducer if the bug
   is security-relevant — the docs explain the private path.

</details>
