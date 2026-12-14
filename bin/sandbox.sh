#!/usr/bin/env bash
# Disposable, rootless container for Tier 2 labs.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="linux-sec-lab:local"
NAME="linux-sec-lab"

usage() {
  cat <<'EOF'
Usage: ./bin/sandbox.sh <command>

  build            build the image (downloads Arch base, installs tools in image)
  shell            interactive root shell, project mounted read-only at /lab
  run <cmd...>     run one command in a fresh container (project read-only)
  lab <lab-dir>    run a lab setup.sh inside a fresh container, then a shell
  status           show runtime and image status
  clean            remove this project's container and image

Nothing is installed or changed on the host. Root inside is namespaced.
EOF
}

runtime() {
  if command -v podman >/dev/null 2>&1; then echo podman
  elif command -v docker >/dev/null 2>&1; then echo docker
  else
    printf 'No podman or docker found. Install one: sudo pacman -S podman\n' >&2
    exit 3
  fi
}

build() {
  local r; r="$(runtime)"
  printf 'Building %s with %s. This uses the network and changes only the image store.\n' "$IMAGE" "$r"
  "$r" build -t "$IMAGE" -f "$ROOT/bin/Containerfile" "$ROOT/bin"
}

ensure_image() {
  local r; r="$(runtime)"
  if ! "$r" image inspect "$IMAGE" >/dev/null 2>&1; then
    printf 'Image %s not found. Run: ./bin/sandbox.sh build\n' "$IMAGE" >&2
    exit 3
  fi
}

run_opts() {
  # Project is read-only. All writes happen in the container's /tmp.
  printf '%s\n' --rm -it --network=none \
    -v "$ROOT":/lab:ro -w /lab
}

cmd_shell() {
  local r; r="$(runtime)"; ensure_image
  # shellcheck disable=SC2046
  exec "$r" run $(run_opts) "$IMAGE" bash
}

cmd_run() {
  local r; r="$(runtime)"; ensure_image
  [[ $# -gt 0 ]] || { usage; exit 2; }
  # shellcheck disable=SC2046
  exec "$r" run $(run_opts) "$IMAGE" "$@"
}

cmd_lab() {
  local lab="${1:-}"
  [[ -n "$lab" ]] || { usage; exit 2; }
  local abs="$ROOT/$lab"
  [[ -f "$abs/setup.sh" ]] || { printf 'No setup.sh at %s\n' "$abs" >&2; exit 2; }
  local inside="/lab/${abs#"$ROOT"/}"
  local r; r="$(runtime)"; ensure_image
  # shellcheck disable=SC2046
  exec "$r" run $(run_opts) "$IMAGE" bash -c "bash '$inside/setup.sh' && bash"
}

cmd_status() {
  local r; r="$(runtime)"
  printf 'runtime: %s\n' "$r"
  "$r" image inspect "$IMAGE" >/dev/null 2>&1 && printf 'image:   %s (present)\n' "$IMAGE" \
    || printf 'image:   %s (missing; run build)\n' "$IMAGE"
  "$r" ps -a --filter "name=^/${NAME}$" 2>/dev/null || true
}

cmd_clean() {
  local r; r="$(runtime)"
  "$r" rm -f "$NAME" >/dev/null 2>&1 || true
  "$r" rmi -f "$IMAGE" >/dev/null 2>&1 || true
  printf 'Removed container %s and image %s (if they existed).\n' "$NAME" "$IMAGE"
}

case "${1:-help}" in
  build) build ;;
  shell) shift; cmd_shell ;;
  run) shift; cmd_run "$@" ;;
  lab) shift; cmd_lab "$@" ;;
  status) cmd_status ;;
  clean) cmd_clean ;;
  *) usage ;;
esac
