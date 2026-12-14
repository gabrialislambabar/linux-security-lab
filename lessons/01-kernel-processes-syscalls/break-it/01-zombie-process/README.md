# Case 01 — a zombie nobody collected

**Path:** `/tmp/linux-security-lab/01-break-it/01-zombie-process/`

`parent.py` forks a worker that exits immediately, then the parent sleeps for 300
seconds without calling `wait()`. A `ps` row with state `Z` will appear.

## Inspect first

```bash
cd /tmp/linux-security-lab/01-break-it/01-zombie-process
python3 parent.py &
ps -eo pid,ppid,stat,comm | grep -E 'python|PID'
```

## Answer before fixing

1. Which process is the zombie, and who is its parent?
2. Why can a zombie not be killed with `kill -9`?
3. What is the minimum fix: kill the parent, wait in the parent, or reboot?

## Fix and verify

Kill the parent process (not the zombie), then re-run the `ps` line. The `Z` row
should disappear. Explain what the kernel does with the zombie's exit status when the
parent exits.

<details><summary>Reveal the expected end state</summary>

The parent must reap the child with `wait()`/`waitpid()`. Killing the parent makes the
child reparent to PID 1 (or a subreaper), which reaps it; the `Z` row disappears. A
zombie holds a PID and a small task entry, not CPU or memory, and cannot be signalled
because it is already dead.

</details>
