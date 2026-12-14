# Case 02 — a failed pipeline stage is hidden

**Path:** `/tmp/linux-security-lab/09-break-it/02-set-e-masked/check.sh`

The script has `set -e`, but `false | true` exits `0` because only the last stage
decides the pipeline status. `echo "pipeline passed"` runs anyway.

## Inspect first

```bash
cd /tmp/linux-security-lab/09-break-it/02-set-e-masked
bash -x check.sh; echo "exit=$?"
```

## Answer before fixing

1. What exit code does the pipeline have, and why?
2. Does `set -e` inspect every stage?
3. Which single option makes the pipeline report a failed stage?

## Fix and verify

Add `pipefail` (combine it into the existing `set` line if you prefer). Run again; the
message should no longer print, and the exit code should be non-zero.

<details><summary>Reveal the expected end state</summary>

`set -euo pipefail` (or add `set -o pipefail`). The pipeline exits `1`, `set -e` stops
the script, and `pipeline passed` is not printed. For commands where a failing stage is
acceptable, handle it explicitly instead of removing `pipefail`.

</details>
