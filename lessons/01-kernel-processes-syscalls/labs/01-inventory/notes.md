# Lab 01 — Inventory notes

## Inventory sheet

| #   | What                              | Command                            | Observed value |
| --- | --------------------------------- | ---------------------------------- | -------------- |
| 1   | Kernel release                    | `uname -r`                         | `7.3.6-17-omarchy` |
| 2   | Full kernel identification        | `uname -a`                         | `Linux gabrial 7.3.6-17-omarchy #1 SMP PREEMPT_DYNAMIC Wed, 09 Dec 2026 04:34:39 +0000 x86_64 GNU/Linux` |
| 3   | CPU model (from the hardware)     | `lscpu`, line `Model name:`        | `Intel(R) Core(TM) i7-8650U CPU @ 1.90GHz` |
| 4   | Logical CPUs                      | `nproc`                            | `8` |
| 5   | MemTotal (kernel-reported)        | `grep MemTotal /proc/meminfo`      | `MemTotal:       16098200 kB` |
| 6   | Online memory (firmware view)     | `lsmem --summary`                  | `Total online memory: 15.9G` |
| 7   | CPU max MHz (hardware/firmware)   | `lscpu`, line `CPU max MHz:`       | `4200.0000` |
| 8   | CPU current MHz (kernel-computed) | `grep -m1 'cpu MHz' /proc/cpuinfo` | `3430.761` (observed values varied: `3430.761`, `708.917`, `800.030`) |

### Extra context from `lsmem --summary`

```text
Memory block size:                128M
Total online memory:             15.9G
Total offline memory:               0B
Memmap on memory parameter:         no
```

---

## Predict

### 1. Will `uname -r` and the `Model name` in `lscpu` change if you reboot? Which one changes when you update the kernel package?

The `uname -r` will not change since it is the release version of the kernel. The kernel
won't change after shutdown, and the model name won't change after reboot either. But the
Linux kernel updates after a system update, so when my Omarchy Linux goes through a kernel
packages update, the kernel release version will update.

### 2. Is `MemTotal` in `/proc/meminfo` equal to the RAM you bought? If not, is it bigger or smaller, and why?

MemTotal will be less then the RAM bought because it is 15.3 Gib. And the total is 15.9,
because kernel reserves memory for itself.
### 3. `lscpu` prints `CPU max MHz`; `/proc/cpuinfo` prints `cpu MHz`. Which one will be the same after you run it twice, and which one will move?

`lscpu` command:

```text
1st try  CPU max MHz:  4200.0000
2nd try  CPU max MHz:  4200.0000
```

`grep -m1 'cpu MHz' /proc/cpuinfo` command:

```text
1st try  cpu MHz : 3238.312
2nd try  cpu MHz : 3197.444
```

The `cpu MHz` will not be the same. It will move. That happens because of dynamic CPU
frequency scaling (power and performance management).

Modern CPUs do not run at a single fixed speed all the time. Instead, the Linux kernel and
your CPU hardware constantly adjust the clock speed (`cpu MHz`) every few milliseconds based
on:

- **Workload:** When the CPU is mostly idle, it lowers the speed to save battery/power and
  reduce heat. When a program needs work done, it boosts the speed up.
- **Temperature and power limits:** Features like Intel Turbo Boost or AMD Precision Boost
  raise or lower the frequency depending on how hot the chip is and how many cores are
  active.

So each time you run `grep -m1 'cpu MHz' /proc/cpuinfo`, you're seeing a live snapshot of
core 0's clock speed at that exact moment.

---

## Explain it back

Write these in `notes.md` in your own words:

1. Which two rows of the sheet are hardware values, and which two are kernel-reported?

Row 1 and Row 2, 5, 8 are kernel reported. While Row 3, 4, 6, 7 are hardware reported. 
2. Why is `MemTotal` lower than the memory the firmware reports?
    Because MemTotal is the kernel-reported total usable RAM installed. While the firmware reports the whole RAM whether be online or offline combined. And it is full memory whether it is available or not. So, firmware reports more memory than MemTotal.
3. Why does `cpu MHz` change between two identical commands but `CPU max MHz` does not?

cpu MHz changes because it is the actual recoreded clock time when the core processor has free space after workload or power limit, temperature. But CPU max MHz doesn't change because it is the maximum limit of the core processor.

---

## What breaks if I change this?

Predict first, then check if you like — none of these change the system:

- `nproc` reports the CPUs *available to your process*. What would `taskset -c 0 nproc`

    nproc tel's the available processor, so, taskset -c 0 nroc gives info about the first processor. 

  report, and why does `nproc --all` disagree? (`taskset` is read-only here.)

the nproc --all doesn't seem to disagree with anything from what i can see after running the command. But i can see that, it gives 8. But the taskset gave 1. I could guess that it gives the first core's info.

- If you booted a kernel with `mem=4G` on the kernel command line, which sheet rows would
  change and which would not?

  mem=4G will imit the linux kernel to use about 4GiB ram and no more ram than that. So, we will have changes in  row 5, 7, 8 while other rows would not change.
- If you compared two machines with the same CPU but different kernels, which rows could
  differ? Which could not?

  the first two rows and the rows with cpu kernel reported info would change.

---

## Command reference

### 1. `uname`

`uname` prints system information.

```text
$ uname --help
Usage: uname [OPTION]...
Print certain system information. With no OPTION, same as -s.

-a, --all                  print all information, in the following order,
                           except omit -p and -i if unknown
-A, --all-labeled          print all information, one labeled field per line,
                           except omit -p and -i if unknown
-s, --kernel-name          print the kernel name
-n, --nodename             print the network node hostname
-r, --kernel-release       print the kernel release
-v, --kernel-version       print the kernel version
-m, --machine              print the machine hardware name
-p, --processor            print the processor type (non-portable)
-i, --hardware-platform    print the hardware platform (non-portable)
-o, --operating-system     print the operating system
--help                     display this help and exit
--version                  output version information and exit
```

**Why and when to use `uname`:** it is used for a quick inspection of basic information —
specifically kernel version, operating system, and CPU architecture.

### 2. `lscpu`

```text
$ lscpu --help
Usage:
 lscpu [options]

Display information about the CPU architecture.

Options:
 -a, --all                    print both online and offline CPUs (default for -e)
 -b, --online                 print online CPUs only (default for -p)
 -B, --bytes                  print sizes in bytes rather than in human readable format
 -C, --caches[=<list>]        info about caches in extended readable format
 -c, --offline                print offline CPUs only
 -J, --json                   use JSON for default or extended format
 -e, --extended[=<list>]      print out an extended readable format
 -p, --parse[=<list>]         print out a parsable format
 -r, --raw                    use raw output format (for -e, -p and -C)
 -s, --sysroot <dir>          use specified directory as system root
 -x, --hex                    print hexadecimal masks rather than lists of CPUs
 --annotate[=<when>]          annotate columns with a tooltip (always|never|auto)
 -y, --physical               print physical instead of logical IDs
 --hierarchic[=when]          use subsections in summary (auto, never, always)
 --output-all                 print all available columns for -e, -p or -C
 --arm-id[=<id>]              print the known ARM implementers and their names. If an id is given, print all the cores for that implementer.
 --arm-model <id>             print the name of the given ARM implementer and model. Requires --arm-id=<id>.

 -H, --list-columns           list the available columns
 -h, --help                   display this help
 -V, --version                display version

For more details see lscpu(1).
```

### 3. Logical CPUs — `nproc`

```text
$ nproc --help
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
```

#### Further explanation — `--ignore=N`

Here, `N` is a placeholder for a number (integer).

- Wrong: `nproc --ignore=` or `nproc --ignore=N` (causes an invalid argument error)
- Right: `nproc --ignore=2`

"The result is guaranteed to be at least 1": if your system has 4 CPUs and you run
`nproc --ignore=2`, it prints 2. If you run `nproc --ignore=10` (or `--ignore=4`), it won't
print 0 or a negative number — it stops at 1, because at least 1 processing unit is always
required.

#### "Available to the current process"

Yes — "current process" means the `nproc` command itself (running inside your
terminal/shell).

It can be less than the total CPUs on your machine if the process is restricted, for example:

- Inside a Docker container or cgroup limited to 2 cores.
- Run with `taskset` (CPU affinity) to pin it to specific cores.
- Limited by `OMP_THREAD_LIMIT`.

#### Online vs offline processors

- **Online processor:** A CPU core that the Linux kernel is actively using and can schedule
  programs onto.
- **Offline processor:** A CPU core that physically exists in your hardware, but has been
  disabled (for power saving, maintenance, or CPU hotplugging). The kernel will not run
  anything on it.

`nproc` (by itself) counts only online processors available to your process. `nproc --all`
counts all installed processors (including offline ones, and ignoring CPU quotas and OpenMP
variables).

#### `OMP_NUM_THREADS` and `OMP_THREAD_LIMIT`

These are environment variables for OpenMP (a library used by programs to run tasks in
parallel). They do not change CPU speed or hardware power — they just tell `nproc` (and
OpenMP programs) a minimum and maximum count of threads/units to report:

- `OMP_NUM_THREADS` sets the minimum number `nproc` will print.
- `OMP_THREAD_LIMIT` sets the maximum number `nproc` will print.

For example, on an 8-core machine:

- `OMP_THREAD_LIMIT=2 nproc` → prints 2 (capped at the maximum).
- `nproc --all` → still prints 8 (ignores OpenMP variables and quotas).

### 4. `MemTotal`

`MemTotal` is not a command. It is a label line inside the `/proc/meminfo` file.

#### `/proc/meminfo`

`/proc/meminfo` is a virtual file generated live by the Linux kernel (it isn't a real file
stored on your hard drive). It reports real-time statistics about your system's memory (RAM
and swap).

If you run `cat /proc/meminfo` or `head /proc/meminfo`, you'll see lines like:

- `MemTotal:` — Total usable RAM installed.
- `MemFree:` — Completely unused RAM.
- `MemAvailable:` — RAM available for starting new programs (includes `MemFree` plus
  cache/buffers the kernel can reclaim).
- `Buffers` / `Cached` — RAM used by the kernel to cache disk data so the system runs faster.
- `SwapTotal` / `SwapFree` — Total and unused swap space (disk space used as overflow when
  RAM fills up).

#### Why is it useful?

- **Exact memory checks:** Quickly see total RAM (`grep MemTotal /proc/meminfo`) or available
  RAM (`grep MemAvailable /proc/meminfo`).
- **Troubleshooting:** Helps diagnose slowdowns, memory leaks, or Out-Of-Memory (OOM)
  crashes by showing where RAM is going (apps vs kernel cache vs swap).
- **Under-the-hood source:** Commands like `free`, `top`, and `htop` actually read
  `/proc/meminfo` to display their numbers. Reading it directly is handy in scripts or
  minimal environments where those tools aren't installed.

### 5. Online memory (firmware view)

```text
$ lsmem --help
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
```

#### Further explanation

**1. What is online memory?**

Online memory is physical RAM that the Linux kernel is actively using and can hand out to
programs right now.

Its opposite is offline memory — RAM that physically exists (for example, in a server or a
virtual machine) but is currently disabled by the kernel and not used until it is brought
online.

**2. What is the firmware view?**

The firmware view is how your system's firmware (BIOS/UEFI/ACPI) or hypervisor reports the
physical memory layout to Linux — showing the actual physical address ranges and memory
blocks installed in the machine.

By comparison, `/proc/meminfo` or `free -h` shows the kernel's usage view (how much RAM is
free, cached, or used by apps), not the physical block layout.

**3. Why do we need to know about them?**

- **Memory hotplugging (VMs & servers):** Adding or removing RAM while a system is running
  without rebooting. You need to see which blocks are online, offline, or `REMOVABLE`.
- **Hardware & NUMA troubleshooting:** Checking whether all installed RAM is actually online
  and seeing which NUMA `NODE` or kernel `ZONES` each memory range belongs to.

**4. How `lsmem` shows them**

When you run `lsmem`, it reads the kernel's sysfs memory blocks and displays a table with
columns such as:

- `RANGE`: Start and end physical memory addresses
- `SIZE`: Size of that memory range
- `STATE`: online or offline
- `REMOVABLE`: yes or no (whether that block can be taken offline)
- `BLOCK`: The memory block number(s)

At the bottom, `lsmem` also prints a summary of Total online memory and Total offline memory
(you can use `lsmem --all` to list every individual block, or `lsmem --summary=only` to see
just the totals).

### Kernel computation

#### 1. What is `/proc/cpuinfo`?

`/proc/cpuinfo` is a virtual file generated live by the Linux kernel (just like
`/proc/meminfo`). It lists detailed hardware information for every CPU core/thread on your
system, including:

- `processor`: The core/thread number (0, 1, 2, ...)
- `model name`: The exact CPU model (e.g., Intel Core / AMD Ryzen)
- `cpu MHz`: The current clock speed of that core
- `cache size`: L2/L3 cache size
- `flags`: CPU features supported by the hardware (such as virtualization or encryption
  instructions)

#### 2. What does `-m1` do in `grep -m1 'cpu MHz' /proc/cpuinfo`?

- `-m1` (short for `--max-count=1`) tells `grep` to stop after finding 1 matching line.
- Because `/proc/cpuinfo` repeats the full block of details for every CPU core, running
  `grep` without `-m1` would print a `cpu MHz` line for every core (e.g., 8 or 16 lines).
- Adding `-m1` makes `grep` print only the first match and exit immediately.
