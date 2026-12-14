#!/usr/bin/env bash
# Structural and safety verification. Does not need root.
#   ./bin/verify-all.sh          structure, bash -n, shellcheck, safety audit
#   ./bin/verify-all.sh --run    also run Tier 0/1 setup+cleanup cycles
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0
run_host=0
[[ "${1:-}" == "--run" ]] && run_host=1

ok()   { printf '  [ok]   %s\n' "$*"; }
bad()  { printf '  [FAIL] %s\n' "$*"; fail=$((fail + 1)); }
note() { printf '  [note] %s\n' "$*"; }

printf '== Structure ==\n'
for f in README.md SAFETY.md GLOSSARY.md PROGRESS.md bin/lib.sh bin/preflight.sh; do
  [[ -f "$ROOT/$f" ]] && ok "$f" || bad "missing $f"
done

for lesson in "$ROOT"/lessons/*/; do
  name="$(basename "$lesson")"
  for f in README.md notes.md resources.md quiz.md; do
    [[ -f "$lesson/$f" ]] && ok "$name/$f" || bad "missing $name/$f"
  done
  [[ -d "$lesson/labs" ]] || bad "missing $name/labs"
  for lab in "$lesson"/labs/*/; do
    [[ -d "$lab" ]] || continue
    lname="$name/$(basename "$lab")"
    for f in setup.sh steps.md CHECK.md cleanup.sh; do
      [[ -f "$lab/$f" ]] && ok "$lname/$f" || bad "missing $lname/$f"
    done
  done
  [[ -d "$lesson/break-it" ]] || bad "missing $name/break-it"
done

[[ -f "$ROOT/capstone/generate.sh" ]] && ok "capstone/generate.sh" || bad "missing capstone/generate.sh"
[[ -f "$ROOT/capstone/self-check.sh" ]] && ok "capstone/self-check.sh" || bad "missing capstone/self-check.sh"

printf '\n== Shell syntax ==\n'
while IFS= read -r -d '' s; do
  if bash -n "$s" 2>/dev/null; then ok "bash -n ${s#"$ROOT"/}"; else bad "syntax: ${s#"$ROOT"/}"; fi
done < <(find "$ROOT" -path "$ROOT/external" -prune -o -name '*.sh' -print0)

printf '\n== Safety audit ==\n'
priv=""
while IFS= read -r -d '' s; do
  tier="$(sed -n '2s/^# tier: *//p' "$s")"
  # Match sudo in command position, not inside a quoted message or a lab name.
  if grep -nE '(^|[;&|()]|\$\()[[:space:]]*(sudo|pkexec|doas)([[:space:]]|$)' "$s" >/dev/null 2>&1; then
    # Sudo is allowed only inside the disposable container (tier 2).
    if [[ "$tier" != "2" ]]; then
      priv+="${s#"$ROOT"/} (tier ${tier:-unset})"$'\n'
    fi
  fi
done < <(find "$ROOT/lessons" "$ROOT/capstone" -name '*.sh' -print0)
if [[ -z "$priv" ]]; then
  ok "no host-privileged commands in lab scripts"
else
  printf '%s' "$priv"
  bad "privileged command(s) outside a tier-2 container script"
fi

sudoers_bad=""
while IFS= read -r -d '' s; do
  tier="$(sed -n '2s/^# tier: *//p' "$s")"
  while IFS= read -r line; do
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ "$line" == *visudo* ]] && continue
    [[ "$tier" == "2" ]] && continue
    sudoers_bad+="${s#"$ROOT"/}: $line"$'\n'
  done < <(grep '/etc/sudoers' "$s" 2>/dev/null || true)
done < <(find "$ROOT/lessons" "$ROOT/capstone" -name '*.sh' -print0)
if [[ -z "$sudoers_bad" ]]; then
  ok "sudoers is only referenced through visudo/container scripts"
else
  printf '%s' "$sudoers_bad"
  bad "a non-container script references /etc/sudoers directly"
fi

if command -v shellcheck >/dev/null 2>&1; then
  printf '\n== ShellCheck ==\n'
  while IFS= read -r -d '' s; do
    if shellcheck -S warning "$s"; then ok "shellcheck ${s#"$ROOT"/}"; else bad "shellcheck: ${s#"$ROOT"/}"; fi
  done < <(find "$ROOT" -path "$ROOT/external" -prune -o -name '*.sh' -print0)
else
  note "shellcheck not installed: sudo pacman -S shellcheck"
fi

if [[ "$run_host" -eq 1 ]]; then
  printf '\n== Tier 0/1 setup -> cleanup ==\n'
  while IFS= read -r -d '' s; do
    tier="$(sed -n '2s/^# tier: *//p' "$s")"
    [[ "$tier" == "0" || "$tier" == "1" ]] || continue
    ldir="$(dirname "$s")"
    printf '  running %s\n' "${s#"$ROOT"/}"
    bash "$s" >/tmp/verify-setup.log 2>&1
    rc=$?
    if [[ "$rc" -eq 0 ]]; then
      ok "setup ${s#"$ROOT"/}"
    elif [[ "$rc" -eq 3 ]]; then
      note "setup ${s#"$ROOT"/} skipped (missing optional tool; lab explains what to install)"
    else
      bad "setup ${s#"$ROOT"/} (exit $rc; see /tmp/verify-setup.log)"
    fi
    if [[ -f "$ldir/cleanup.sh" ]]; then
      bash "$ldir/cleanup.sh" >/dev/null 2>&1 || bad "cleanup ${ldir#"$ROOT"/}"
    fi
  done < <(find "$ROOT/lessons" -name setup.sh -print0)
fi

printf '\n== Result ==\n'
if [[ "$fail" -eq 0 ]]; then
  printf 'PASS: structure, syntax, and safety checks are clean.\n'
else
  printf 'FAIL: %d problem(s).\n' "$fail"
  exit 1
fi
