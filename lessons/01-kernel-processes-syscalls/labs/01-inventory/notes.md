# Inventory sheet — Lab 01

Fill in every "your value" cell with the exact string the command printed.
Do not round, reformat, or convert units.

| #   | What                              | Command                            | Your value                                                                                                    |
| --- | --------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| 1   | Kernel release                    | `uname -r`                         | 7.3.6-17-omarchy                                                                                              |
| 2   | Full kernel identification        | `uname -a`                         | Linux gabrial 7.3.6-17-omarchy #1 SMP PREEMPT_DYNAMIC Wed, 09 Dec 2026 04:34:39 +0000 x86_64 GNU/Linux        |
| 3   | CPU model (from the hardware)     | `lscpu`, line `Model name:`        | Model name: Intel(R) Core(TM) i7-8650U CPU @ 1.90GHz                                                          |
| 4   | Logical CPUs                      | `nproc`                            | 8                                                                                                             |
| 5   | MemTotal (kernel-reported)        | `grep MemTotal /proc/meminfo`      | MemTotal: 16098200 kB                                                                                         |
| 6   | Online memory (firmware view)     | `lsmem --summary`                  | Memory block size: 128M, Total online memory: 15.9G ,Total offline memory: 0B, Memmap on memory parameter: no |
| 7   | CPU max MHz (hardware/firmware)   | `lscpu`, line `CPU max MHz:`       | CPU max MHz: 4200.0000, CPU max MHz: 4200.0000                                                                |
| 8   | CPU current MHz (kernel-computed) | `grep -m1 'cpu MHz' /proc/cpuinfo` | cpu MHz : 3430.761, cpu MHz : 708.917, cpu MHz : 800.030                                                      |

Rows 7 and 8 are a pair: the same CPU frequency, one value from the hardware and one
computed by the kernel. Put both numbers next to each other and write one sentence
explaining why they are different.

Write your answers in `notes.md` before you run anything:

1. Will `uname -r` and the `Model name` in `lscpu` change if you reboot? Which one changes
   when you update the kernel package?

   The uname -r will not change since it is the release version of kernel. Kernel won't change after shutdown. And model name won't change after reboot either. But the linux kernel updates after system update. So, when my omarchy linux goes on kernel packages update, the kernel release version will update.

2. Is `MemTotal` in `/proc/meminfo` equal to the RAM you bought? If not, is it bigger or
   smaller, and why?

  MemTotal is the total usable RAM installed. so, in /proc/meminfo, it will be the same as the installed ram that i have. not bigger nor smaller.

3. `lscpu` prints `CPU max MHz`, `/proc/cpuinfo` prints `cpu MHz`. Which one will be the same
   after you run it twice, and which one will move?

  lscpu command
1 try CPU max MHz:             4200.0000
2 try CPU max MHz:             4200.0000
grep -m1 'cpu MHz' /proc/cpuinfo command
1 try cpu MHz		: 3238.312
2 try cpu MHz		: 3197.444

The cpu MHz will not be the same. It will move. That happens because of dynamic CPU frequency scaling (power and performance management).

Modern CPUs do not run at a single fixed speed all the time. Instead, the Linux kernel and your CPU hardware constantly adjust the clock speed (cpu MHz) every few milliseconds based on:

• Workload: When the CPU is mostly idle, it lowers the speed to save battery/power and reduce heat. When a program needs work done, it boosts the speed up.
• Temperature and power limits: Features like Intel Turbo Boost or AMD Precision Boost raise or lower the frequency depending on how hot the chip is and how many cores are active.

So each time you run grep -m1 'cpu MHz' /proc/cpuinfo, you're seeing a live snapshot of core 0's clock speed at that exact moment.


---

# Explanation on commands

## 1. uname command

uname prints system information.

##### uname --help

uname --help
Usage: uname [OPTION]...
Print certain system information. With no OPTION, same as -s.

-a, --all print all information, in the following order,
except omit -p and -i if unknown
-A, --all-labeled print all information, one labeled field per line,
except omit -p and -i if unknown
-s, --kernel-name print the kernel name
-n, --nodename print the network node hostname
-r, --kernel-release print the kernel release
-v, --kernel-version print the kernel version
-m, --machine print the machine hardware name
-p, --processor print the processor type (non-portable)
-i, --hardware-platform print the hardware platform (non-portable)
-o, --operating-system print the operating system
--help
display this help and exit
--version
output version information and exit

##### Why and when to use uname

It's used for quick inspect basic information - specifically kernel version, operating system and CPU architecture.

## 2. lscpu command

lscpu --help

Usage:
lscpu [options]

Display information about the CPU architecture.

Options:
-a, --all print both online and offline CPUs (default for -e)
-b, --online print online CPUs only (default for -p)
-B, --bytes print sizes in bytes rather than in human readable format
-C, --caches[=<list>] info about caches in extended readable format
-c, --offline print offline CPUs only
-J, --json use JSON for default or extended format
-e, --extended[=<list>] print out an extended readable format
-p, --parse[=<list>] print out a parsable format
-r, --raw use raw output format (for -e, -p and -C)
-s, --sysroot <dir> use specified directory as system root
-x, --hex print hexadecimal masks rather than lists of CPUs
--annotate[=<when>] annotate columns with a tooltip (always|never|auto)
-y, --physical print physical instead of logical IDs
--hierarchic[=when] use subsections in summary (auto, never, always)
--output-all print all available columns for -e, -p or -C
--arm-id[=<id>] print the known ARM implementers and their names. If an id is given, print all the cores for that implementer.
--arm-model <id> print the name of the given ARM implementer and model. Requires --arm-id=<id>.

-H, --list-columns list the available columns
-h, --help display this help
-V, --version display version

For more details see lscpu(1).

## 3. Logical CPU's nproc

nproc --help

Usage: nproc [OPTION]...

Print the number of processing units `available to the current process`,
which may be less than the number of online processors.
If the 'OMP_NUM_THREADS' or 'OMP_THREAD_LIMIT' environment variables are set,
then they will determine the minimum and maximum returned value respectively.

      --all
         print the number of installed processors,
         disregarding any OpenMP environment variables, or CPU quotas.
      --ignore=N
         if possible, exclude N processing units.
         The result is guaranteed to be at least 1.
      --help
         display this help and exit
      --version
         output version information and exit

##### Further Explanation

**--ignore=N**

Here, N is a placeholder for a number. (integer)

• Wrong: nproc --ignore= or nproc --ignore=N (causes an invalid argument error)
• Right: nproc --ignore=2

"The result is guaranteed to be at least 1":
If your system has 4 CPUs and you run nproc --ignore=2, it prints 2. If you run nproc --ignore=10 (or --ignore=4), it won't print 0 or a negative number—it stops at 1, because at least 1 processing unit is always required.

---

**available to the current process**

Yes—current process means the nproc command itself (running inside your terminal/shell).

It can be less than the total CPUs on your machine if the process is restricted, for example:

• Inside a Docker container or cgroup limited to 2 cores.
• Run with taskset (CPU affinity) to pin it to specific cores.
• Limited by OMP_THREAD_LIMIT.

---

**Online vs. Offline Processors**

• Online processor: A CPU core that the Linux kernel is actively using and can schedule programs onto.
• Offline processor: A CPU core that physically exists in your hardware, but has been disabled (for power saving, maintenance, or CPU hotplugging). The kernel will not run anything on it.

nproc (by itself) counts only online processors available to your process. nproc --all counts all installed processors (including offline ones, and ignoring CPU quotas and OpenMP variables).

---

**OMP_NUM_THREADS and OMP_THREAD_LIMIT**

These are environment variables for OpenMP (a library used by programs to run tasks in parallel). They do not change CPU speed or hardware power—they just tell nproc (and OpenMP programs) a minimum and maximum count of threads/units to report:

• OMP_NUM_THREADS sets the minimum number nproc will print.
• OMP_THREAD_LIMIT sets the maximum number nproc will print.

For example, on an 8-core machine:

• OMP_THREAD_LIMIT=2 nproc → prints 2 (capped at the maximum).
• nproc --all → still prints 8 (ignores OpenMP variables and quotas).

## 4. Memtotal

MemTotal is not a command. It is a label line inside /proc/meminfo file.

##### /proc/meminfo

/proc/meminfo is a virtual file generated live by the Linux kernel (it isn't a real file stored on your hard drive). It reports real-time statistics about your system's memory (RAM and swap).

What's inside it?

If you run cat /proc/meminfo or head /proc/meminfo, you'll see lines like:

• MemTotal: Total usable RAM installed.
• MemFree: Completely unused RAM.
• MemAvailable: RAM available for starting new programs (includes MemFree plus cache/buffers the kernel can reclaim).
• Buffers / Cached: RAM used by the kernel to cache disk data so the system runs faster.
• SwapTotal / SwapFree: Total and unused swap space (disk space used as overflow when RAM fills up).

Why is it useful?

• Exact memory checks: Quickly see total RAM (grep MemTotal /proc/meminfo) or available RAM (grep MemAvailable /proc/meminfo).
• Troubleshooting: Helps diagnose slowdowns, memory leaks, or Out-Of-Memory (OOM) crashes by showing where RAM is going (apps vs. kernel cache vs. swap).
• Under-the-hood source: Commands like free, top, and htop actually read /proc/meminfo to display their numbers. Reading it directly is handy in scripts or minimal environments where those tools aren't installed.

## 5. Online memory (firmware view)

❯ lsmem --help

Usage:
 lsmem [options]

List the ranges of available memory with their online status.

Options:
 -J, --json           use JSON output format
 -P, --pairs          use key="value" output format
 -a, --all            list each individual memory block
 -b, --bytes          print SIZE in bytes rather than in human readable format
 -n, --noheadings     don't print headings
 -o, --output <list>  output columns
     --output-all     output all columns
 -r, --raw            use raw output format
 -S, --split <list>   split ranges by specified columns
 -s, --sysroot <dir>  use the specified directory as system root
     --summary[=when] print summary information (never,always or only)

 -h, --help           display this help
 -V, --version        display version

Available output columns:
      RANGE  start and end address of the memory range
       SIZE  size of the memory range
      STATE  online status of the memory range
  REMOVABLE  memory is removable
      BLOCK  memory block number or blocks range
       NODE  numa node of memory
      ZONES  valid zones for the memory range
 CONFIGURED  configuration status of the memory range
 MEMMAP-ON-MEMORY  memmap-on-memory status of the memory range

For more details see lsmem(1).

##### Further explanation

1. What is Online Memory?

Online memory is physical RAM that the Linux kernel is actively using and can hand out to programs right now.

Its opposite is offline memory—RAM that physically exists (for example, in a server or a virtual machine) but is currently disabled by the kernel and not used until it is brought online.

──────

2. What is the Firmware View?

The firmware view is how your system's firmware (BIOS/UEFI/ACPI) or hypervisor reports the physical memory layout to Linux—showing the actual physical address ranges and memory blocks installed in the machine.

By comparison, /proc/meminfo or free -h shows the kernel's usage view (how much RAM is free, cached, or used by apps), not the physical block layout.

──────

3. Why do we need to know about them?

• Memory hotplugging (VMs & servers): Adding or removing RAM while a system is running without rebooting. You need to see which blocks are online, offline, or REMOVABLE.
• Hardware & NUMA troubleshooting: Checking whether all installed RAM is actually online and seeing which NUMA NODE or kernel ZONES each memory range belongs to.

──────

4. How lsmem shows them

When you run lsmem, it reads the kernel's sysfs memory blocks and displays a table with columns such as:

• RANGE: Start and end physical memory addresses
• SIZE: Size of that memory range
• STATE: online or offline
• REMOVABLE: yes or no (whether that block can be taken offline)
• BLOCK: The memory block number(s)

At the bottom, lsmem also prints a summary of Total online memory and Total offline memory (you can use lsmem --all to list every individual block, or lsmem --summary=only to see just the totals)

## Kernel-Computation

1. What is /proc/cpuinfo?

/proc/cpuinfo is a virtual file generated live by the Linux kernel (just like /proc/meminfo). It lists detailed hardware information for every CPU core/thread on your system, including:

• processor: The core/thread number (0, 1, 2, ...)
• model name: The exact CPU model (e.g., Intel Core / AMD Ryzen)
• cpu MHz: The current clock speed of that core
• cache size: L2/L3 cache size
• flags: CPU features supported by the hardware (such as virtualization or encryption instructions)
──────
2. What does -m1 do in grep -m1 'CPU MHz' /proc/cpuinfo?

• -m1 (short for --max-count=1) tells grep to stop after finding 1 matching line.
• Because /proc/cpuinfo repeats the full block of details for every CPU core, running grep without -m1 would print a CPU MHz line for every core (e.g., 8 or 16 lines).
• Adding -m1 makes grep print only the first match and exit immediately.
