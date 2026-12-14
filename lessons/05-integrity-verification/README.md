# Lesson 05 — Integrity and verification

## Goal

Prove that a file has not changed, even when its size and timestamp have been
preserved, and separate "the bytes are unchanged" from "the bytes came from the
person I think they did".

## Words you need first

- **Hash** — a fixed-length fingerprint of contents. One changed byte changes the
  hash; the same bytes always give the same hash.
- **Integrity** — the contents are exactly what they were when you recorded them.
  It says nothing about who wrote them.
- **Authenticity** — the contents came from a specific key holder. A signature gives
  authenticity; a hash alone does not.
- **Manifest** — a file listing paths and their expected hashes, used as a baseline.
- **Signature** — a cryptographic value made with a private key that anyone with the
  public key can verify.
- **IMA (Integrity Measurement Architecture)** — a kernel subsystem that measures
  files (hashes them) and can appraise them against a known-good value.
  **Measurement** records evidence; **appraisal** blocks execution/reads.
- **EVM (Extended Verification Module)** — protects a file's security metadata, such
  as extended attributes, with a signature or HMAC.
- **`pacman -Qkk`** — asks the package database whether installed files still match
  the package. It is a read-only check.

## What you will be able to do

1. Build a hash baseline and detect a change that preserves size and mtime.
2. Distinguish integrity from authenticity and verify a signature.
3. Check installed package files against the package database.
4. Explain IMA/EVM and show whether measurement is active without changing it.

## Order of work

1. `labs/01-hash-baseline` — record and verify (Tier 1, ~15 min)
2. `labs/02-detect-tamper` — same size, same mtime, different bytes (Tier 1, ~20 min)
3. `labs/03-package-file-check` — `pacman -Qkk` (Tier 0, ~15 min)
4. `labs/04-signatures-and-ima` — sign/verify and read LSM state (Tier 1/0, ~25 min)
5. `break-it/` — three integrity incidents (Tier 1, ~30 min)

## Safety tier

Everything is read-only or inside `/tmp/linux-security-lab/`. The IMA part only
**reads** `/sys/kernel/security/`; it never writes, enables appraisal, or changes a
profile. Enforcement belongs in the optional VM (`vm/README.md`).

## Before you start

```bash
./bin/preflight.sh
```

`sha256sum` and `ssh-keygen` are already installed. `pacman` is needed for lab 03.

## When you are done

Tick Lesson 05 in `PROGRESS.md`. A pass means you can explain why two files with the
same `stat` output can still differ, and why a matching hash is not proof of origin.
