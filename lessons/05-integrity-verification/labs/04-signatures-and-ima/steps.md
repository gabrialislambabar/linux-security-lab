# Lab 04 — Signatures, authenticity, and IMA

**Tier:** 1 · **Time:** 25 min · **Outcome:** distinguish integrity from authenticity and show IMA state read-only.

## Predict

Write in `notes.md`: if the SHA-256 matches but the signature fails, which property is
broken — integrity or authenticity? If the signature is valid but you do not trust
the public key, what do you actually know?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/05-04-signatures-ima`, an Ed25519
key pair, `artifact.txt`, and `ima-sheet.md`. Exit `0`.

If it fails: `missing 'ssh-keygen'` means OpenSSH is absent; install it only if you
choose to.

### 2. Sign the artifact

```bash
cd /tmp/linux-security-lab/05-04-signatures-ima && ssh-keygen -Y sign -f signing_key -n file artifact.txt
```

Expected: `Signing file artifact.txt` and `Write signature to artifact.txt.sig`.

What can go wrong: `Couldn't load private key` means the key path is wrong; you must
be in the lab directory.

### 3. Verify with the public key

```bash
cd /tmp/linux-security-lab/05-04-signatures-ima && ssh-keygen -Y verify -f allowed_signers -I learner -n file -s artifact.txt.sig < artifact.txt
```

Expected: `Good "file" signature for learner`. Exit `0`.

What can go wrong: `Could not verify signature` means the identity in
`allowed_signers` does not match `-I learner`, or you passed the `.pub` file instead of
the allowed-signers file. `Signature verification failed` means the content changed.

### 4. Change one byte and verify again

```bash
cd /tmp/linux-security-lab/05-04-signatures-ima && printf 'X' | dd of=artifact.txt bs=1 seek=0 conv=notrunc status=none
```

Expected: no output.

```bash
cd /tmp/linux-security-lab/05-04-signatures-ima && ssh-keygen -Y verify -f allowed_signers -I learner -n file -s artifact.txt.sig < artifact.txt; echo "exit=$?"
```

Expected: `Signature verification failed: incorrect signature` and a non-zero exit
(this ssh-keygen returns `255`; some versions return `1`).

What can go wrong: `Good signature` means the byte did not change; check `dd`.

### 5. Read the LSM and IMA state (no writes)

```bash
cat /sys/kernel/security/lsm
```

Expected: a comma-separated list. On this machine it is
`lockdown,capability,landlock,yama,bpf,ima,evm`. It always includes `capability`.

What can go wrong: `No such file` means securityfs is not mounted. Report that; do
not mount it yourself.

### 6. Read IMA's interface

```bash
ls /sys/kernel/security/ima
```

Expected: files such as `ascii_runtime_measurements`, `runtime_measurements_count`,
`violations`. On this machine the directory exists.

What can go wrong: if `ima` is absent from the LSM list, the directory may not exist.
That is a valid result: IMA is not active on this kernel.

### 7. Count measurements without changing anything

```bash
wc -l /sys/kernel/security/ima/ascii_runtime_measurements 2>/dev/null || echo "no measurement file"
```

Expected: a count, or the fallback message. Reading is safe; writing is forbidden.

## Observe

The hash in the signature covers the content. Verification also checks **who** signed
it: the private key holder. IMA measurement records hashes in a kernel log; it is
evidence, not enforcement. Appraisal is the enforcement half, and it stays off on the
host.

## Explain it back

1. What does the signature add beyond the SHA-256 baseline in lab 02?
2. What does IMA measurement record, and what does it not do?
3. Why does `ima` appearing in `/sys/kernel/security/lsm` not mean appraisal is
   enforcing anything?

## What breaks if I change this?

Predict, then test:

- Regenerate `artifact.txt.sig` with a different key. Does the old public key verify?
- Copy the valid signature to a different file name. Does `-n file` still matter?
- Delete `artifact.txt.sig`. What exit code does verification give?

## Clean up

```bash
./cleanup.sh
```

Expected: directory removed, including the private key. The key was lab-only.
