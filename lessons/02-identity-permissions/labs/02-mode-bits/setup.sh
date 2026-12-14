#!/usr/bin/env bash
# tier: 2
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

if [[ ! -f /lab/README.md ]]; then
  say "This lab needs three real users, so it runs in the disposable container:"
  say "  ./bin/sandbox.sh lab lessons/02-identity-permissions/labs/02-mode-bits"
  exit 3
fi
is_root || die "run this inside the container (sandbox.sh lab runs it as root)"

LAB="$(lab_init "02-02-mode-bits")"
printf 'Lab directory: %s\n' "$LAB"
chmod 755 "$LAB"

for u in alice bob carol; do
  id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"
done
getent group devs >/dev/null || groupadd devs
usermod -aG devs bob
usermod -aG devs alice

mk() { # mk <path> <owner:group> <mode> <text>
  printf '%s\n' "$4" > "$1"
  chown "$2" "$1"
  chmod "$3" "$1"
}
mk "$LAB/m1-owner-only.txt" alice:alice 640 "m1: owner rw, group r, other none"
mk "$LAB/m2-group-read.txt" alice:devs 640 "m2: owner rw, devs group r"
mk "$LAB/m3-other-read.txt" alice:alice 644 "m3: everyone can read"
mk "$LAB/m4-private.txt"    alice:alice 600 "m4: only alice"

mkdir -p "$LAB/m5-dir"
mk "$LAB/m5-dir/secret.txt" alice:alice 640 "m5: parent directory gates access"
chown alice:alice "$LAB/m5-dir"
chmod 750 "$LAB/m5-dir"

cp /usr/bin/true "$LAB/m6-true"
chown alice:alice "$LAB/m6-true"
chmod 711 "$LAB/m6-true"

cat > "$LAB/probe.sh" <<'EOF'
#!/usr/bin/env bash
# usage: ./probe.sh alice|bob|carol
set -u
u="${1:-}"
[[ -n "$u" ]] || { echo "usage: $0 alice|bob|carol" >&2; exit 2; }
cd "$(dirname "$0")" || exit 1
printf '%-18s %-24s %s %s %s\n' CASE PATH r w x
for spec in \
  "m1 m1-owner-only.txt" \
  "m2 m2-group-read.txt" \
  "m3 m3-other-read.txt" \
  "m4 m4-private.txt" \
  "m5 m5-dir/secret.txt" \
  "m6 m6-true"; do
  id="${spec%% *}"; f="${spec#* }"
  r=0; w=0; x=0
  runuser -u "$u" -- test -r "$f" && r=1
  runuser -u "$u" -- test -w "$f" && w=1
  runuser -u "$u" -- test -x "$f" && x=1
  printf '%-18s %-24s %s %s %s\n' "$id" "$f" "$r" "$w" "$x"
done
EOF
chmod +x "$LAB/probe.sh"
chmod 755 "$LAB/probe.sh"

printf 'Created six fixtures and %s\n' "$LAB/probe.sh"
printf '\nPredict the matrix in notes.md, then run:\n'
printf '  ./probe.sh alice\n  ./probe.sh bob\n  ./probe.sh carol\n'
printf '\nPaths and modes:\n'
stat -c '%A %a %U:%G %n' "$LAB"/m1-owner-only.txt "$LAB"/m2-group-read.txt \
  "$LAB"/m3-other-read.txt "$LAB"/m4-private.txt "$LAB"/m5-dir "$LAB"/m5-dir/secret.txt \
  "$LAB"/m6-true
