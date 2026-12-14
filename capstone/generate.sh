#!/usr/bin/env bash
# tier: 2
# Generate a random permission/ownership audit. Writes only /tmp/capstone.
set -euo pipefail

WORK="${CAPSTONE_DIR:-/tmp/capstone}"
KEY="$WORK/answer-key.tsv"
HOST_MODE=0
[[ "${1:-}" == "--host" ]] && HOST_MODE=1

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# Refuse to wipe a directory this script did not create.
if [[ -e "$WORK" && ! -f "$WORK/.capstone-lab" ]]; then
  die "refusing to remove $WORK: it exists and has no .capstone-lab marker"
fi

if [[ "$HOST_MODE" -eq 0 ]]; then
  [[ "$(id -u)" -eq 0 ]] || die "container mode must run as root; use --host for the host fallback"
  getent passwd alice >/dev/null || useradd -m alice
  getent passwd bob   >/dev/null || useradd -m bob
  getent passwd svcapp >/dev/null || \
    useradd --system --no-create-home --shell /usr/sbin/nologin svcapp
  getent group shared >/dev/null || groupadd shared
  usermod -aG shared alice 2>/dev/null || true
fi

umask 022
rm -rf -- "$WORK"
mkdir -p -- "$WORK"
chmod 755 -- "$WORK"
touch -- "$WORK/.capstone-lab"
: > "$KEY"
chmod 600 -- "$KEY"

ACL=""
record() {
  local id="$1" rel="$2" owner="$3" group="$4" mode="$5" acl="$6"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$id" "$rel" "$owner" "$group" "$mode" "$acl" >> "$KEY"
}

# make_case <id> <relpath> <expected-mode> <planted-mode> <expected-owner>
#           <expected-group> <planted-owner> <planted-group> <kind> [content]
make_case() {
  local id="$1" rel="$2" emode="$3" pmode="$4"
  local eowner="$5" egroup="$6" powner="$7" pgroup="$8" kind="$9"
  local content="${10:-}"
  local path="$WORK/$rel"

  if [[ "$HOST_MODE" -eq 1 ]]; then
    eowner="$(id -un)"; egroup="$(id -gn)"
    powner="$eowner"; pgroup="$egroup"
  fi

  mkdir -p -- "$(dirname -- "$path")"
  if [[ "$kind" == dir ]]; then
    mkdir -p -- "$path"
  else
    printf '%s\n' "$content" > "$path"
  fi

  [[ "$HOST_MODE" -eq 0 ]] && chown "$powner:$pgroup" "$path"
  chmod "$pmode" "$path"
  record "$id" "$rel" "$eowner" "$egroup" "$emode" "$ACL"
}

case_ssh_key() {
  make_case c1 home/alice/.ssh/id_ed25519 600 644 \
    alice alice root root file "FAKE PRIVATE KEY — lab only, never a real key"
}
case_app_config() {
  make_case c2 srv/app/config.env 640 644 \
    svcapp svcapp root root file "API_KEY=not-a-real-key"
}
case_upload() {
  make_case c3 srv/app/upload 750 777 svcapp svcapp root root dir
}
case_shared_drop() {
  make_case c4 srv/shared/drop 1777 777 root shared root root dir
}
case_deploy_script() {
  make_case c5 srv/app/run.sh 750 4755 \
    svcapp svcapp root root file $'#!/bin/sh\necho deploy'
}
case_root_secret() {
  make_case c6 rootfs/etc/secret.conf 600 644 \
    root root root root file "LAB_ONLY_SECRET=not-real"
}
case_logs_dir() {
  make_case c7 srv/app/logs 750 755 svcapp svcapp root root dir
}
case_backup() {
  make_case c8 srv/app/backup.tar 600 666 \
    svcapp svcapp root root file "not a real archive"
}
case_acl_report() {
  ACL="u:bob:r--"
  make_case c9 srv/app/report.txt 640 664 \
    svcapp svcapp svcapp svcapp file "report contents"
  setfacl -m u:bob:rw- -- "$WORK/srv/app/report.txt"
  ACL=""
}
case_helper() {
  make_case c10 usr/local/bin/helper 755 777 \
    root root root root file $'#!/bin/sh\necho helper'
}

POOL=(case_ssh_key case_app_config case_upload case_shared_drop case_deploy_script
      case_root_secret case_logs_dir case_backup case_helper)
[[ "$HOST_MODE" -eq 0 ]] && POOL+=(case_acl_report)

mapfile -t chosen < <(printf '%s\n' "${POOL[@]}" | shuf -n 7)
for fn in "${chosen[@]}"; do "$fn"; done

# Key stays root-only in the container and user-only on the host.
chmod 600 -- "$KEY"
[[ "$HOST_MODE" -eq 0 ]] && chown root:root -- "$KEY"

printf '\nGenerated %d cases under %s\n\n' "${#chosen[@]}" "$WORK"
printf '%-4s %-38s %s\n' CASE PATH "WHAT TO INSPECT"
printf '%-4s %-38s %s\n' ---- ---- "---------------"
while IFS=$'\t' read -r id rel _owner _group _mode _acl; do
  printf '%-4s %-38s %s\n' "$id" "/tmp/capstone/$rel" "owner, group, mode, ACL"
done < "$KEY"

printf '\nThe answer key is %s (root-only in the container).\n' "$KEY"
if [[ "$HOST_MODE" -eq 1 ]]; then
  printf 'Host mode: ownership cases were planted as you; only modes/sticky/ACL are wrong.\n'
  printf 'For real wrong owners, use the container: ./capstone/run.sh\n'
  printf 'Fix what you find, then run: bash capstone/self-check.sh --host\n'
else
  printf 'Fix what you find, then run: sudo /tmp/capstone/self-check.sh\n'
fi
