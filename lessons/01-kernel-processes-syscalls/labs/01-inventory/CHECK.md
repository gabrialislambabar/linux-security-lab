# CHECK — Lab 01

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `./setup.sh` exit status | `0`, and the first line is `Lab directory: /tmp/linux-security-lab/01-01-inventory` | Non-zero or `run this as your normal user, not root`: you are in a root shell, or `bin/lib.sh` is missing — re-run from the lab directory |
| 2 | Sheet exists and is writable | `test -f /tmp/linux-security-lab/01-01-inventory/inventory-sheet.md` exits `0` | Re-run `./setup.sh`; it recreates the directory from scratch |
| 3 | Row 1 (kernel release) | One token, matching `^[0-9]+\.[0-9]+\.[0-9]+-` (e.g. `7.3.6-15-omarchy`), **identical** to the third word of `cat /proc/version` | If it contains spaces you copied `uname -a` into row 1 |
| 4 | Row 2 (full id) | Starts with `Linux `, contains `#1 SMP`, ends with `x86_64 GNU/Linux` | `#1 PREEMPT` or another arch string is fine — record it exactly; it is evidence for lab 04 |
| 5 | Row 3 (CPU model) | Non-empty, and equals the value of the `model name` line in `/proc/cpuinfo` | `QEMU Virtual CPU`/`AMD EPYC` inside a VM is correct; an empty cell is not |
| 6 | Row 4 (logical CPUs) | `nproc` == `grep -c ^processor /proc/cpuinfo` == `lscpu`'s `CPU(s):` value (all `8` on the reference machine) | If `nproc` is smaller, you are in a cpuset/cgroup; row 4 must say which number you recorded |
| 7 | Row 5 (MemTotal) | Matches `^MemTotal: +[0-9]+ kB$`; the unit is `kB`, not `MB`/`GiB` | A value that looks like bytes means you read the wrong file |
| 8 | Row 6 (online memory) | `Total online memory: <N>G` where `N` × 1024 × 1024 kB is **greater** than MemTotal | `This system does not support memory blocks` is an accepted answer — record the exact line and say so |
| 9 | Rows 7 and 8 (frequency pair) | Both numeric, and `CPU max MHz` ≥ `cpu MHz`; `cpu MHz` typically differs between two runs | If `cpu MHz` is absent, both cells must say `not reported by this kernel` |
| 10 | Nothing left behind | After `./cleanup.sh`, `test -e /tmp/linux-security-lab/01-01-inventory` exits `1` and cleanup printed `Removed /tmp/linux-security-lab/01-01-inventory` | `Nothing to remove` means setup never ran; a leftover directory means cleanup was not run |

## Explain-it-back rubric

- Award yourself a pass only if you mention: that `uname -r`/`/proc/version` are the kernel
  reporting on itself while `Model name` and `CPU max MHz` come from the CPU and firmware;
  that `MemTotal` is **lower** than the firmware's online memory because the kernel reserves
  RAM for itself; and that `cpu MHz` is computed live by the kernel (so it moves) whereas the
  maximum is a fixed hardware/firmware value.
- A pass also requires naming **one** concrete pair from your own sheet, with the two numbers
  side by side. "Hardware is what the CPU says" without an example is not a pass.
