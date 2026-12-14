#!/usr/bin/env bash
# tier: 1
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)/bin/lib.sh"

refuse_root
need python3 "python is required; see the lesson README (do not install from this script)"
need ss "iproute2 is required; see the lesson README"

LAB="$(lab_init "07-03-network-ports")"

# A document root with one file, so a request has something to fetch.
mkdir -p "$LAB/www"
printf '<!doctype html>\n<title>lab 07-03</title>\n<h1>linux-security-lab</h1>\n' \
  >"$LAB/www/index.html"

# Do not fight another process for a port here: that is the break-it lesson.
if ss -ltnH 'sport = :8080' | grep -q .; then
  die "port 8080 is already in use; see what owns it with: ss -ltnp 'sport = :8080'"
fi

# Localhost only: --bind 127.0.0.1 means nothing outside this machine can connect.
nohup python3 -m http.server --bind 127.0.0.1 --directory "$LAB/www" 8080 \
  >"$LAB/server.log" 2>&1 &
printf '%s\n' "$!" >"$LAB/server.pid"

# Wait (up to ~10 s) until the socket is really listening.
for _ in $(seq 1 50); do
  ss -ltnH 'sport = :8080' | grep -q . && break
  sleep 0.2
done
ss -ltnH 'sport = :8080' | grep -q . \
  || die "the Python server did not come up; read $LAB/server.log"

printf 'Lab directory: %s\n' "$LAB"
printf 'Server: python3 -m http.server on 127.0.0.1:8080 (loopback only)\n'
printf 'PID file: %s (pid %s)\n' "$LAB/server.pid" "$(cat "$LAB/server.pid")"
printf 'Server log: %s\n' "$LAB/server.log"
printf 'Everything here is writable by you only, nothing is installed.\n'
printf 'Stop the server and delete the directory with: ./cleanup.sh\n'
