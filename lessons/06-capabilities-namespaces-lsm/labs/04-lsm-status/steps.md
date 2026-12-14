# Lab 04 — Which LSM is active?

**Tier:** 0 · **Time:** 15 min · **Outcome:** show which LSMs are active and in what mode, and explain DAC vs MAC.

## Predict

Write in `notes.md`: is every kernel built with SELinux and AppArmor? If a module is
compiled in, does that mean it is enforcing?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/06-04-lsm-status` and a sheet.
Exit `0`.

### 2. The active list

```bash
cat /sys/kernel/security/lsm
```

Expected: a comma-separated list. On this machine:
`lockdown,capability,landlock,yama,bpf,ima,evm`. `capability` is always present.

What can go wrong: `No such file` means securityfs is not mounted. Report that; do
not mount it yourself.

### 3. Your process label

```bash
cat /proc/self/attr/current
```

Expected: an empty line on a system with no major MAC module, or a label such as
`unconfined` for AppArmor. Record exactly what you see.

What can go wrong: an empty output is not an error. It means no LSM sets a label on
this process.

### 4. Lockdown mode

```bash
cat /sys/kernel/security/lockdown
```

Expected: `[none] integrity confidentiality` (the brackets mark the active mode) or a
similar list.

What can go wrong: missing file means lockdown is not compiled in; record it.

### 5. What interfaces exist?

```bash
ls /sys/kernel/security
```

Expected: entries such as `lsm`, `lockdown`, `ima`, `evm`, `integrity`, possibly
`apparmor` or `selinux`.

What can go wrong: an empty directory means securityfs is present but no module
exported anything; compare with step 2.

### 6. Optional vendor tools

```bash
aa-status 2>/dev/null || echo "aa-status not installed"
```

Expected: AppArmor profiles and modes, or the fallback message. Do not load a profile.

## Observe

The LSM list is ordered: checks run in that order, and the first denial wins. The
presence of `ima` or `evm` says the module is active for measurement; it does not
prove appraisal is enforcing. DAC (`rwx`/ACLs) is checked too, and an LSM adds policy
on top.

## Explain it back

1. What is the difference between DAC and MAC, using one concrete example each?
2. Why does `capability` appear first, and what does it check?
3. Does `ima` in the list mean files cannot be modified? Why not?

## What breaks if I change this?

Predict only; never change enforcement on the host:

- If AppArmor were enforcing a profile that denied `/etc/shadow`, which check would
  deny first: the `rwx` bits or the LSM?
- If you removed `landlock` from the boot list, would existing sandboxes keep their
  restrictions? (No; they are tied to the running kernel's LSM state.)

## Clean up

```bash
./cleanup.sh
```

Expected: scratch directory removed. No LSM state changed.
