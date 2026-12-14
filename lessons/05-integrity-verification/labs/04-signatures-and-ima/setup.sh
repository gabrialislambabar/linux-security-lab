#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need ssh-keygen "openssh is required for the signature half"
LAB="$(lab_init "05-04-signatures-ima")"
printf 'Lab directory: %s\n' "$LAB"

ssh-keygen -q -t ed25519 -N '' -C 'linux-security-lab' -f "$LAB/signing_key"
printf 'learner %s\n' "$(cat "$LAB/signing_key.pub")" > "$LAB/allowed_signers"
printf 'release: 1.0\nartifact: demo\n' > "$LAB/artifact.txt"
cp -p "$LAB/artifact.txt" "$LAB/artifact.reference.txt"

cat > "$LAB/ima-sheet.md" <<'EOF'
# Signature and IMA observations

| Item | Command | Observed |
|---|---|---|
| Active LSMs | `cat /sys/kernel/security/lsm` | |
| My attr/current | `cat /proc/self/attr/current` | |
| securityfs IMA directory | `ls /sys/kernel/security/ima` | |
| IMA measured files | `wc -l /sys/kernel/security/ima/ascii_runtime_measurements` (if present) | |

## Questions
1. What does the signature prove that SHA-256 does not?
2. What does IMA measurement record, and does it block anything?
3. What would IMA appraisal add, and why are you not enabling it here?
EOF

printf 'Generated an Ed25519 key and %s\n' "$LAB/artifact.txt"
printf 'Sign and verify it, then read the IMA files without changing them.\n'
