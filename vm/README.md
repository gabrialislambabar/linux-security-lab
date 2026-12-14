# Optional VM — enforcement practice

Everything in `lessons/` inspects LSMs and IMA **read-only**. This folder is the only
place where enforcement may be changed, and only inside a VM you own. Nothing here
downloads, boots, or changes anything automatically.

## Why a VM

AppArmor, SELinux, and IMA appraisal are host-wide. Enforcing a wrong policy can lock
you out or block boot. A disposable VM makes that recoverable. Do not test enforcement
on the Omarchy host.

## What to practice (after the labs)

1. **AppArmor** — in an Ubuntu/Debian VM, write a profile that denies reading a test
   file, load it in complain mode, check the audit log, then enforce it. Verify the
   denial, then remove the profile.
2. **SELinux** — in a Fedora VM, check `getenforce`, set a file's context with
   `chcon` on a test file, watch a denial in the audit log, and restore the context
   with `restorecon`.
3. **IMA appraisal** — only if the VM kernel supports it: measure a file, inspect
   `/sys/kernel/security/ima/ascii_runtime_measurements`, and read the kernel docs
   before enabling appraisal. Keep a snapshot you can roll back.

## Getting a VM

Use the official image page for the distribution you choose, or install
`qemu-full`/`virt-manager` from Arch and create a VM with a snapshot. I did not verify
a specific image URL, so none is listed here. Prefer the distribution's own download
page.

## Non-negotiable rules

- Snapshot before changing a policy.
- Never copy a policy or kernel command line from the VM to the host.
- Never run `setenforce`, `aa-enforce`, `aa-complain`, or write to
  `/sys/kernel/security/ima` on the host.
- If a VM will not boot after a policy change, roll back the snapshot; do not try to
  repair the host by copying VM files.
- This VM work is optional. The Week 1 outcomes are already covered by the read-only
  labs; enforcement is a bonus, not a requirement.

## What to record

In `notes.md` for Lesson 06, add: distribution, kernel, LSM list, the policy you
changed, the exact denial message, and the rollback step. That is the evidence that
you practiced enforcement safely.
