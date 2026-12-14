#!/usr/bin/env bash
# Read-only. Detects tools and prints which lab tier is available.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ok=0; missing=0

check() {
  local name="$1" why="${2:-}" path
  if path="$(command -v "$name" 2>/dev/null)"; then
    printf '  [ok]      %-18s %s\n' "$name" "$path"
    ok=$((ok + 1))
  else
    printf '  [missing] %-18s %s\n' "$name" "$why"
    missing=$((missing + 1))
  fi
}

printf '== Linux Security Lab preflight ==\n'
printf 'Project: %s\n' "$ROOT"
printf 'Kernel:  %s\n' "$(uname -r)"
printf 'User:    %s (uid=%s)\n\n' "$(id -un)" "$(id -u)"

printf 'Core inspection tools:\n'
for t in id ls stat getfacl namei sudo capsh getcap lsns ps uname; do check "$t"; done

printf '\nTier 1 (/tmp labs):\n'
for t in chmod umask sha256sum ssh-keygen bash; do check "$t"; done

printf '\nTier 2 (namespaced multi-user):\n'
check podman "install: sudo pacman -S podman"
check docker "alternative to podman"
if command -v unshare >/dev/null 2>&1; then
  check unshare
  if unshare -Ur true 2>/dev/null; then
    printf '  [ok]      unprivileged user namespaces work\n'
  else
    printf '  [note]    unprivileged user namespaces are restricted on this kernel\n'
  fi
fi

printf '\nTier 3 (user services):\n'
check systemctl
check journalctl
if command -v systemctl >/dev/null 2>&1 && systemctl --user is-system-running >/dev/null 2>&1; then
  printf '  [ok]      systemd user manager is running\n'
else
  printf '  [note]    systemd user manager is not responding\n'
fi

printf '\nNetworking and performance:\n'
for t in ip ss free vmstat df top ps; do check "$t"; done
for t in htop stress-ng iostat sar; do check "$t" "optional"; done

printf '\nTeaching/verification extras:\n'
for t in strace shellcheck pacman git; do check "$t" "optional"; done

printf '\nTier 4 (optional):\n'
check qemu-system-x86_64 "only needed for vm/ enforcement labs"

printf '\n== Verdict ==\n'
if command -v podman >/dev/null 2>&1 || command -v docker >/dev/null 2>&1; then
  printf 'Tier 2 available: users, ownership, ACLs, sudoers, capabilities, capstone.\n'
else
  printf 'Tier 2 NOT available: multi-user and sudoers labs will stop and explain.\n'
fi
if command -v systemctl >/dev/null 2>&1; then
  printf 'Tier 3 available: user units, logs, ports, performance labs.\n'
fi
printf 'Tier 1 always available: /tmp permission and hash labs.\n'
printf '\nNext: lessons/02-identity-permissions/labs/01-who-am-i/steps.md\n'
printf 'Missing tools are optional; each lab names a fallback. Nothing was changed.\n'
