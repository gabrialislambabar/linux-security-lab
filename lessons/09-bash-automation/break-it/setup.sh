#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)/bin/lib.sh"

refuse_root
LAB="$(lab_init "09-break-it")"
printf 'Lab directory: %s\n\n' "$LAB"

C1="$LAB/01-unquoted-vars"; mkdir -p "$C1/data" "$C1/backup"
printf 'one\n' > "$C1/data/a file.txt"
printf 'two\n' > "$C1/data/b.txt"
cat > "$C1/backup.sh" <<'EOF'
#!/usr/bin/env bash
set -u
cd "$(dirname "$0")"
for f in $(ls data); do
  cp $f backup/$f
done
EOF
chmod 755 "$C1/backup.sh"

C2="$LAB/02-set-e-masked"; mkdir -p "$C2"
cat > "$C2/check.sh" <<'EOF'
#!/usr/bin/env bash
set -e
false | true
echo "pipeline passed"
EOF
chmod 755 "$C2/check.sh"

C3="$LAB/03-world-writable-script"; mkdir -p "$C3"
printf '#!/usr/bin/env bash\necho "deploy helper"\n' > "$C3/deploy.sh"
chmod 777 "$C3/deploy.sh"

C4="$LAB/04-parse-error"; mkdir -p "$C4"
cat > "$C4/report.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
if [[ -f report.txt ]]; then
  echo "report exists"
EOF
chmod 755 "$C4/report.sh"

printf '%-28s %-52s %s\n' "CASE" "PATH" "SYMPTOM"
printf '%-28s %-52s %s\n' "01-unquoted-vars" "$C1/backup.sh" "filename with a space breaks"
printf '%-28s %-52s %s\n' "02-set-e-masked" "$C2/check.sh" "failure hidden by the pipeline"
printf '%-28s %-52s %s\n' "03-world-writable-script" "$C3/deploy.sh" "anyone can edit the deploy helper"
printf '%-28s %-52s %s\n' "04-parse-error" "$C4/report.sh" "bash -n refuses to parse it"
printf '\nRead each README first, then fix the script in place.\n'
