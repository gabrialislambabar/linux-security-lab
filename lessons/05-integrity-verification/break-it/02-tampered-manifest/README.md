# Case 02 — the manifest was edited too

**Path:** `/tmp/linux-security-lab/05-break-it/02-tampered-manifest/`

`manifest.sha256` matches the current `data.bin`, so a naive check passes. A second
copy, `manifest.sha256.buildserver`, disagrees.

## Inspect first

```bash
cd /tmp/linux-security-lab/05-break-it/02-tampered-manifest
sha256sum -c manifest.sha256
cat manifest.sha256 manifest.sha256.buildserver
```

## Answer before fixing

1. Why does `sha256sum -c manifest.sha256` report `OK`?
2. Which artifact is more trustworthy, and what evidence supports that?
3. What must be true for a manifest to detect an attacker who can write this
   directory?

## Fix and verify

Compare the two manifests and the file. Write the corrected baseline from the
build-server copy, then re-check. Explain why the file, not the local manifest, is
the thing that changed.

<details><summary>Reveal the expected end state</summary>

The build-server manifest's hash does not match `data.bin`; the local manifest was
rewritten to agree with the tampered file. Restore the known-good `data.bin` or use
the build-server hash. A manifest is only as trustworthy as its storage: sign it, or
keep it read-only/off-system.

</details>
