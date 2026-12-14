# Case 01 — memory pressure

**Path:** `/tmp/linux-security-lab/08-break-it/01-memory-hog/hog.sh`

The script allocates 300 MiB and holds it for 15 seconds. It is bounded by `timeout`.

## Inspect first

```bash
/tmp/linux-security-lab/08-break-it/01-memory-hog/hog.sh &
free -h
ps aux --sort=-%mem | head -6
cat /proc/pressure/memory 2>/dev/null || echo "no PSI"
```

## Answer before fixing

1. Which memory number moved: `free`, `available`, `buff/cache`, or swap?
2. Which process is responsible, and how do you prove it?
3. What is the safe way to bound this workload: a shorter timeout, a cgroup
   `MemoryMax`, or more swap?

## Fix and verify

Stop the process or let the 15 seconds expire. Re-measure `available`; it should
recover. Then start it again inside a memory-limited scope (for example
`systemd-run --user --scope -p MemoryMax=128M ...`) and record what the process sees.

<details><summary>Reveal the expected end state</summary>

`available` falls by roughly 300 MiB while the process runs; `ps` names the Python
process; `available` recovers after it exits. A cgroup `MemoryMax` makes the workload
fail or reclaim instead of pressuring the whole machine. Swap is not a fix; it moves
the pressure to disk and increases latency.

</details>
