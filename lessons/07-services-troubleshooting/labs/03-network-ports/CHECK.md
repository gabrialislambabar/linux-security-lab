# CHECK — Lab 07-03

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | `cat /tmp/linux-security-lab/07-03-network-ports/server.pid` | one integer, e.g. `204913` | Missing file = setup did not complete; read `server.log`. |
| 2 | `ss -ltnp 'sport = :8080' \| wc -l` | `1` (exactly one listener) | `2` or more = a second server on the same port; `0` = nothing listening, re-run `./setup.sh`. |
| 3 | Local address column of that line | `127.0.0.1:8080` | `0.0.0.0:8080` or `[::]:8080` means it binds every interface — reachable from the network, and the wrong choice for a lab. |
| 4 | `ss -ltnp 'sport = :8080' \| grep -o 'pid=[0-9]*'` | `pid=<the same number as server.pid>` | Different number or empty: another process owns the socket, or it is another user's (then `pid=` is hidden). |
| 5 | `ps -o args= -p "$(cat .../server.pid)"` | contains all of `http.server`, `--bind 127.0.0.1`, and `8080` | `no such process` = the PID is gone, so the `ss` row belongs to someone else. |
| 6 | `ip addr show lo \| grep 127.0.0.1` | a line containing `inet 127.0.0.1/8` | `inet 127.0.0.1/32` or a missing `lo` means the loopback setup was tampered with. |
| 7 | `ip route get 127.0.0.1` | contains `dev lo` and contains **no** ` via ` | Any `via` means you asked about a non-local address; check the address you typed. |
| 8 | `ip route` | contains one `default via ...` line | No `default` line = no internet route; loopback still works, note it and move on. |
| 9 | `python3 -c "... urlopen('http://127.0.0.1:8080/').status"` | `200` | `ConnectionRefusedError` = nothing listening; re-run `./setup.sh`. |
| 10 | `grep -c 'GET /' .../server.log` | ≥ `1` | `0` with a `200` in check 9 means the request hit a different listener. |
| 11 | After `./cleanup.sh`: `ss -ltn 'sport = :8080' \| wc -l` | `0` | Non-zero means the server survived cleanup; kill the exact PID from `ps`, never a wildcard kill. |
| 12 | The chain in `notes.md` | socket → PID (ss) → PID (pid file) → program (`ps`), all four numbers identical | Any mismatch means you recorded evidence from two different processes. |

## Explain-it-back rubric

Award yourself a pass only if you mention:

- that a socket is identified by **address + port + protocol**, and that the local
  address `127.0.0.1` versus `0.0.0.0` decides who can reach it;
- that `pid=` from `ss` and the PID in the pid file must be the **same number**, and
  that `ps` is what turns a number into a program and a user;
- that loopback traffic is delivered internally, so `ip route get 127.0.0.1` shows
  `dev lo` and no gateway;
- that `ss -p` only reveals process details for sockets you own, so on a shared
  machine the socket/process link needs another source (the service's own log, or a
  privileged view you do not have here);
- one concrete way an unexpected listener on `0.0.0.0` is a security problem (it is
  reachable by anyone on the network, serving whatever directory the server was
  started in).
