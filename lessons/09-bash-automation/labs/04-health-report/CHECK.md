# CHECK — Lab 04

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Setup | Script + shim + `reports/` path, exit `0` | Re-run from the lab directory |
| 2 | Six headings | SYSTEM HEALTH REPORT, CPU INFORMATION, MEMORY USAGE, DISK USAGE, TOP PROCESSES, TIMESTAMP | Missing heading: compare with the script you edited |
| 3 | Report file | `reports/system-health.txt` exists and contains the same headings | Empty/missing: `mkdir -p` failed or output path wrong |
| 4 | Normal run | Exit `0`, all sections populated | Non-zero: read the first error line |
| 5 | Forced failure | With `PATH=$PWD/shim`, disk section says `df unavailable` | `df: command not found` means the guard is missing |
| 6 | Failure exit | Exit `0` while reporting the missing tool | Exit `127` means the failure is still fatal |
| 7 | Honesty | The other five sections still appear in the no-df report | An empty report is not a handled failure |
| 8 | Explanation | You connect `set -e`/`pipefail` to the fatal unguarded command | "It just failed" is incomplete |
| 9 | Optional lint | ShellCheck clean or explicitly marked unavailable | Do not install tools just to pass |
| 10 | Cleanup | Directory removed | Copy the script before cleanup if keeping it |

## Explain-it-back rubric

A pass mentions: `set -e` exits on a failing command; `pipefail` makes a pipeline
fail if any stage fails; `command -v` checks availability without running the tool;
`tee` writes screen and file; and a missing optional tool can be reported without
erasing the rest of the report.
