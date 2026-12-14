# Case 04 — a script the shell cannot parse

**Path:** `/tmp/linux-security-lab/09-break-it/04-parse-error/report.sh`

The `if` block is missing its closing `fi`.

## Inspect first

```bash
bash -n /tmp/linux-security-lab/09-break-it/04-parse-error/report.sh; echo "exit=$?"
```

## Answer before fixing

1. Which construct is unclosed?
2. Why does `bash -n` fail before any command runs?
3. What is the minimum fix: add the missing token, rewrite the block, or delete the
   script?

## Fix and verify

Add the missing `fi`, then run `bash -n` again. It should exit `0` with no output. Run
the script; the branch should behave as written.

<details><summary>Reveal the expected end state</summary>

```bash
if [[ -f report.txt ]]; then
  echo "report exists"
fi
```

`bash -n` parses without executing. A parse error means no line of the script can be
trusted to run as intended.

</details>
