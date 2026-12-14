# Case 03 — parsing `/proc` by position

**Path:** `/tmp/linux-security-lab/01-break-it/03-proc-parser-bug/`

`parse-proc.sh meminfo sample-meminfo.txt` prints `MemTotal: 2048 MiB`. The sample
starts with `DirectMap1G`, not `MemTotal`.

## Inspect first

```bash
cd /tmp/linux-security-lab/01-break-it/03-proc-parser-bug
head -3 sample-meminfo.txt
./parse-proc.sh meminfo sample-meminfo.txt
grep '^MemTotal:' sample-meminfo.txt
```

## Answer before fixing

1. Why does the script read `DirectMap1G`'s value?
2. What is the correct key-based lookup for `MemTotal`?
3. What other `/proc` files would break a line-number parser?

## Fix and verify

Change the `meminfo` branch to select the line by key, then convert kB to MiB
correctly. Re-run; the result should be `15928 MiB` (16310504 / 1024, rounded down).

<details><summary>Reveal the expected end state</summary>

```bash
total="$(awk '/^MemTotal:/ {print $2}' "$file")"
echo "MemTotal: $((total / 1024)) MiB"
```

`/proc/meminfo` line order is not a stable API. Parse by field name, and state the
unit explicitly. The same bug class appears in parsers for `/proc/stat`,
`/proc/net/*`, and `df` output.

</details>
