# Case 03 — CPU saturation

**Path:** `/tmp/linux-security-lab/08-break-it/03-cpu-hog/hog.sh`

The script burns one CPU for 20 seconds under `timeout`.

## Inspect first

```bash
/tmp/linux-security-lab/08-break-it/03-cpu-hog/hog.sh &
vmstat 1 5
ps aux --sort=-%cpu | head -6
cat /proc/loadavg
```

## Answer before fixing

1. Does `vmstat` show high `us`/`sy` and low `id`? By how much on this CPU count?
2. Which process is responsible?
3. What is the difference between a busy CPU and a saturated machine?

## Fix and verify

Stop it or let the timeout expire. Confirm the process is gone and the load average
falls. Then run the same script under `systemd-run --user --scope -p CPUQuota=25%` and
compare the CPU time it gets.

<details><summary>Reveal the expected end state</summary>

One burner raises `us` and lowers `id`; on a 4-CPU machine it uses about 25% of total
capacity. `ps` names the burner. A single busy CPU is not necessarily a bottleneck;
a saturated machine has more runnable work than CPUs. The safe bound is a cgroup
`CPUQuota` or a shorter `timeout`, not `nice` as a security control.

</details>
