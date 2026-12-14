# Case 01 — silent file swap

**Path:** `/tmp/linux-security-lab/05-break-it/01-silent-file-swap/`

`app.conf` was replaced. Its size and mtime still match `app.conf.orig` and
`baseline.sha256`.

## Inspect first

```bash
cd /tmp/linux-security-lab/05-break-it/01-silent-file-swap
stat -c '%s %y %n' app.conf app.conf.orig
sha256sum -c baseline.sha256
```

## Answer before fixing

1. Which evidence proves the change: `stat` or the hash?
2. Why can an attacker preserve both size and mtime?
3. What would make this baseline trustworthy even if the attacker can edit files in
   this directory?

## Fix and verify

Restore the original bytes only if this were a real incident (here, copy
`app.conf.orig` back). Then re-run the hash check. Write one sentence on why the
baseline must live somewhere the attacker cannot write, or be signed.

<details><summary>Reveal the expected end state</summary>

`sha256sum -c baseline.sha256` prints `app.conf.orig: OK`; `app.conf` fails until it
is restored from the known-good copy. The lesson: hashes detect content changes that
`stat` cannot, but an unsigned baseline stored beside the file is not tamper-proof.
A signature (lab 04) or an off-system/read-only baseline is needed.

</details>
