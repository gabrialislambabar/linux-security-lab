# Lab 01 — The capability surface

**Tier:** 0 · **Time:** 15 min · **Outcome:** enumerate and decode process and file capabilities.

## Predict

Write in `notes.md`: a normal user shell runs with UID 1000. Does it hold any
capabilities? Does root hold all of them? What is the bounding set for?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/06-01-capability-surface` and a
sheet. Exit `0`.

If it fails: `missing 'capsh'` means libcap is absent; use `grep Cap
/proc/self/status` and skip the decode step.

### 2. Your own capabilities

```bash
capsh --print
```

Expected: a `Current:` line with an empty or all-zero set, a `Bounding set:` list,
and `Securebits`. For a normal shell, `Current: =` is common.

What can go wrong: if `Current` lists many capabilities, you are running as root or
inside a privileged container. Record that; it changes the interpretation.

### 3. Raw masks

```bash
grep '^Cap' /proc/self/status
```

Expected: four lines: `CapInh`, `CapPrm`, `CapEff`, `CapBnd`, each a 16-digit hex
mask. For UID 1000, `CapEff` is usually `0000000000000000`.

What can go wrong: values vary by kernel and container; the names matter more than
the exact digits.

### 4. Decode a mask

```bash
capsh --decode=0000000000000000
```

Expected: no capability names (an empty set). Try the value from your `CapBnd` line
instead to see names.

What can go wrong: a mask with the wrong number of hex digits decodes oddly; copy
the full 16 digits.

### 5. File capabilities on the system

```bash
getcap -r /usr/bin 2>/dev/null | head
```

Expected: a short list, or nothing. Common entries are
`cap_net_raw=ep` on `ping` or `cap_net_bind_service=ep` on a helper.

What can go wrong: `getcap: command not found` means libcap is absent; use
`getfattr -m security.capability` instead, or skip this step.

## Observe

Capabilities replace the single "root or not" question with many small ones. A
process can have a capability in its permitted set but not its effective set, and the
bounding set limits what it can ever gain.

## Explain it back

1. What are the four masks in `/proc/self/status`?
2. Why is the bounding set a security boundary even for root?
3. Which capability corresponds to binding port 80?

## What breaks if I change this?

Predict, then test with `capsh` only (no writes):

- `capsh --drop=cap_net_raw -- -c 'getcap -r /usr/bin'` — does dropping from the
  bounding set change what files show? Why not?
- If a file has `cap_net_bind_service=ep` and your bounding set lacks it, can the
  program bind port 80?

## Clean up

```bash
./cleanup.sh
```

Expected: scratch directory removed. No capabilities were changed.
