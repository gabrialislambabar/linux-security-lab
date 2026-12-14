# Case 02 — I/O saturation

**Path:** `/tmp/linux-security-lab/08-break-it/02-io-hog/hog.sh`

The script writes a 400 MiB file with `dd conv=fdatasync` and is bounded by `timeout`.

## Inspect first

```bash
/tmp/linux-security-lab/08-break-it/02-io-hog/hog.sh &
vmstat 1 5
cat /proc/loadavg
df -h /tmp
```

## Answer before fixing

1. Which `vmstat` columns move: `us`, `sy`, `wa`, `bo`, `bi`?
2. Does `df` show the disk is full? Does that tell you it is slow?
3. How can load rise while CPU utilization stays low?

## Fix and verify

Let it finish or stop it. Remove `io.bin` (cleanup does). Re-run with a smaller
`count` or under an I/O limit and compare `vmstat`. Write one sentence naming the
resource from two measurements.

<details><summary>Reveal the expected end state</summary>

`bo` is high, `wa` may rise, and load can rise because tasks wait in uninterruptible
sleep. `df` shows capacity consumed, not saturation. The proof is `bo` plus `wa`/PSI,
not "the disk is 40% full". The safe bound is a shorter timeout or a cgroup I/O
limit, not deleting files to make `df` look better.

</details>
