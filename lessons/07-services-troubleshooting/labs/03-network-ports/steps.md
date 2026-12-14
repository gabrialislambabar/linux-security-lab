# Lab 07-03 — Network ports

**Tier:** 1 · **Time:** 15–30 min · **Outcome:** I can map a listening socket to its
process and route.

Run every command below from this directory
(`lessons/07-services-troubleshooting/labs/03-network-ports`).

## Predict

Write your answer before running anything:

1. The server is started with `--bind 127.0.0.1`. In `ss -ltnp`, will the local
   address column read `0.0.0.0:8080`, `127.0.0.1:8080`, or `[::]:8080`?
2. `ss -ltnp` without root: does it show a `users:(("process",pid=...))` field for
   **another** user's socket? For your own?
3. `ip route get 127.0.0.1` — will it print a `via <gateway>`, or no gateway at all?

## Run

### 1. Setup

```bash
./setup.sh
```

Expected: `Lab directory: /tmp/linux-security-lab/07-03-network-ports`, then
`PID file: .../server.pid (pid <number>)`.
If it fails: `port 8080 is already in use` means something else owns the port —
identify it with `ss -ltnp 'sport = :8080'` and stop the old lab with
`./cleanup.sh` before retrying.

### 2. The PID your setup recorded

```bash
cat /tmp/linux-security-lab/07-03-network-ports/server.pid
```

Expected: one number and a newline, for example `204913`.
What can go wrong: `No such file or directory` means `setup.sh` did not finish —
run it again; read `server.log` if it still fails.

### 3. What is listening

```bash
ss -ltnp 'sport = :8080'
```

Expected: one `LISTEN` line whose local address is `127.0.0.1:8080` and whose last
field is `users:(("python3",pid=<number>,fd=<n>))`.
What can go wrong: no rows at all means the server died (`server.log` has the
traceback, usually `Address already in use`). A local address of `0.0.0.0:8080`
means `--bind` was dropped from the command.

### 4. Extract just the PID the kernel reports

```bash
ss -ltnp 'sport = :8080' | grep -o 'pid=[0-9]*'
```

Expected: `pid=<number>`, the same number section 2 printed.
What can go wrong: no output but section 3 showed a LISTEN row → the socket belongs
to another user, and `ss` hides `pid=` for sockets you do not own. That is a
permissions fact worth remembering, not a bug.

### 5. Match socket → process

```bash
ps -o pid,user,args -p "$(cat /tmp/linux-security-lab/07-03-network-ports/server.pid)"
```

Expected: one row, user = your username, args =
`python3 -m http.server --bind 127.0.0.1 --directory /tmp/linux-security-lab/07-03-network-ports/www 8080`.
What can go wrong: `no such process` means the PID is gone; the `ss` line would then
belong to a different program that reused the number.

### 6. Which address is loopback

```bash
ip addr show lo
```

Expected: `inet 127.0.0.1/8 scope host lo` among the interface's lines.
What can go wrong: `Device "lo" does not exist` is impossible on a normal host; you
are probably inside a stripped container.

### 7. The routing table

```bash
ip route
```

Expected: a `default via <gateway> dev <iface>` line plus one route per local subnet
(for example `192.168.1.0/24 dev wlan0 proto kernel scope link src 192.168.1.x`).
What can go wrong: an empty table means no default route — you can still reach
`127.0.0.1`, which is exactly the next section's point.

### 8. How the kernel would route to loopback

```bash
ip route get 127.0.0.1
```

Expected: `local 127.0.0.1 dev lo src 127.0.0.1` — no `via`, no gateway, because
loopback is delivered inside the machine.
What can go wrong: `RTNETLINK answers: Network is unreachable` means the loopback
route was removed (rare, and serious).

### 9. Fetch the page from the server

```bash
python3 -c "import urllib.request;print(urllib.request.urlopen('http://127.0.0.1:8080/').status)"
```

Expected: `200`.
What can go wrong: `ConnectionRefusedError` means nothing is listening on 8080 —
re-check section 3. `URLError` with `timed out` means something is filtering
loopback traffic; check `ss -ltnp` again and think before changing anything.

### 10. Prove the request reached *this* server

```bash
grep -c 'GET /' /tmp/linux-security-lab/07-03-network-ports/server.log
```

Expected: `1` or more — `http.server` logs one line per request.
What can go wrong: `0` with a successful section 9 means your request went to a
different listener on the same port; re-run sections 3 and 5.

## Observe

Write these four facts in `notes.md`, as a single chain:

`socket 127.0.0.1:8080` → `pid <number>` (from `ss`) → `pid <number>` (from
`server.pid`) → `python3 ... http.server ...` (from `ps`).

Then note what `ss -ltnp` **cannot** show you as a normal user, and how that limits
an investigation (you can see the socket and its owner only if it is yours).

## Explain it back

1. Why does `127.0.0.1` need no gateway, while `1.1.1.1` does?
2. `0.0.0.0:8080` versus `127.0.0.1:8080` as a listening address: which one is
   reachable from other machines, and why is that a security decision?
3. Which of the three facts — socket, PID, route — would you lose if the process
   were running as another user, and what would you need then?

## What breaks if I change this?

Before trying it: predict what `ss -ltnp 'sport = :8080'` shows if you rebind to
`--bind 0.0.0.0`. Then run `./cleanup.sh`, edit your own command to
`python3 -m http.server --bind 0.0.0.0 --directory ... 8080 &`, and look. Write down
the difference in the **Local Address** column and where the exposed file now lives.
Stop it before continuing.

## Clean up

```bash
./cleanup.sh
```

Expected: `Stopped python3 http.server (pid <number>)` then
`Removed /tmp/linux-security-lab/07-03-network-ports`.
