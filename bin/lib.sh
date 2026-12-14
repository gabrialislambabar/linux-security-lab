#!/usr/bin/env bash
# Shared helpers for lab scripts. Sourced, never executed directly.
set -euo pipefail

LAB_BASE="/tmp/linux-security-lab"

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
need() { command -v "$1" >/dev/null 2>&1 || die "missing '$1' — $2"; }

is_root() { [[ "${EUID:-$(id -u)}" -eq 0 ]]; }
refuse_root() {
  is_root && die "run this as your normal user, not root (root would defeat the lab)"
  return 0
}

lab_path() {
  local id="$1"
  [[ "$id" =~ ^[a-z0-9][a-z0-9.-]*$ ]] || die "invalid lab id: $id"
  printf '%s/%s' "$LAB_BASE" "$id"
}

# lab_init <id> — (re)create /tmp/linux-security-lab/<id> and print it.
lab_init() {
  local id="$1" d
  d="$(lab_path "$id")"
  case "$d" in "$LAB_BASE"/*) ;; *) die "refusing to create $d" ;; esac
  rm -rf -- "$d"
  mkdir -p -- "$d"
  chmod 755 -- "$LAB_BASE"
  printf '%s\n' "$d"
}

# lab_cleanup <id> — remove only that lab's directory.
lab_cleanup() {
  local id="$1" d
  d="$(lab_path "$id")"
  case "$d" in "$LAB_BASE"/*) ;; *) die "refusing to remove $d" ;; esac
  if [[ -e "$d" ]]; then
    rm -rf -- "$d"
    say "Removed $d"
  else
    say "Nothing to remove at $d"
  fi
}

container_runtime() {
  if command -v podman >/dev/null 2>&1; then echo podman; return 0; fi
  if command -v docker >/dev/null 2>&1; then echo docker; return 0; fi
  return 1
}

require_tier2() {
  container_runtime >/dev/null || die "this lab needs rootless podman or docker.
Install one (for example: sudo pacman -S podman) or skip this lab.
See SAFETY.md. Refusing to fake multi-user ownership on the host."
}

# Run a command as a named user inside the disposable container.
# Used by setup scripts that are already executing inside the container.
as_user() {
  local user="$1"; shift
  need runuser "util-linux"
  runuser -u "$user" -- "$@"
}

header() {
  printf '\n== %s ==\n' "$*"
}

expect_file() {
  [[ -e "$1" ]] || die "expected $1 to exist; run setup.sh first"
}
