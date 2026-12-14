# Capstone — permission and ownership audit

You are handed a small filesystem with randomly planted access-control mistakes.
For each one you must:

1. Find it.
2. Explain the concrete risk in one or two sentences.
3. Apply the **minimum** fix, not `chmod 777` and not `chown -R`.

`self-check.sh` scores the end state. It does not print the expected values.

## Run it (container, recommended — real owners)

```bash
./bin/sandbox.sh build        # once
./capstone/run.sh
```

`run.sh` starts a disposable container, generates 7 random cases under
`/tmp/capstone`, then drops you into an `auditor` shell. Root-owned files and
service-owned files are real here.

Inside the auditor shell:

```bash
sudo ls -laR /tmp/capstone
sudo getfacl /tmp/capstone/srv/app/report.txt 2>/dev/null || true
sudo find /tmp/capstone -printf '%M %u:%g %p\n'
```

Fix with `sudo chown`, `sudo chmod`, `sudo setfacl`. On a file that already has an
ACL, remember that `chmod` changes the mask; `cases.md` shows the three-part `setfacl`
form that actually reaches the minimum mode. Then score:

```bash
sudo /tmp/capstone/self-check.sh
```

Exit the shell when done; the container is removed with everything in it.

## Run it without a container (permissions only, no wrong owners)

```bash
bash capstone/generate.sh --host
bash capstone/self-check.sh --host
```

Ownership cases are skipped and the script says so. Mode bits, sticky bit, and ACL
cases still work.

## Clean up (host mode only)

```bash
bash capstone/cleanup.sh
```

Container mode needs no cleanup: `--rm` deletes the container and `/tmp` with it.

## How you are scored

Each case passes only if the path's owner, group, mode, and (where relevant) ACL
match the minimum correct state exactly. Too broad fails. Too restrictive also
fails, because it would break the service that needs the file.

You also lose the "minimum fix" check if any unexpected world-writable regular file
exists, or if the answer key was readable by a non-root user.

A pass is 7/7. Below that, re-read `cases.md`, inspect the failing path, and decide
which category it belongs to before changing anything.

## Write the explanation

Copy `templates/explain.md` to `explanations.md` and fill one section per case. The
self-check cannot grade prose; your notes are what prove understanding.
