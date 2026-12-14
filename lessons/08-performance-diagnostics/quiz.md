# Quiz — Lesson 08

1. What exactly does load average count?
2. A 4-CPU machine has load 8. Is CPU utilization necessarily 100%? Why or why not?
3. Which `free -h` column estimates what a new program can use without swapping?
4. `df -h` says 40% used, but writes are slow. What else must you measure?
5. What does `CPUQuota=50%` mean in a systemd scope?

## Answers

<details><summary>Show answers</summary>

1. The average number of tasks that are runnable (waiting for CPU) or in
   uninterruptible sleep (usually waiting for I/O), over 1/5/15 minutes.
2. No. Load counts more than CPU demand. If several tasks are in `D` state waiting
   for a slow disk, load can be 8 while CPUs are partly idle.
3. `available`. `free` excludes reclaimable page cache and is usually small.
4. I/O saturation/latency: `vmstat` (`wa`, `bi`/`bo`), `/proc/pressure/io`, or
   `iostat` if installed. Capacity and throughput are different questions.
5. It limits the group to 50% of **one** CPU's time (50% of a single core), not 50%
   of the whole machine. With 4 CPUs, the machine-wide ceiling is 12.5%.

</details>
