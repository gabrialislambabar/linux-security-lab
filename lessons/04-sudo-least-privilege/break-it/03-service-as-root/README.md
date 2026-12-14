# Case 03 — a static file server running as root

**Path:** `/tmp/linux-security-lab/04-break-it/03-service-as-root/lab-rootsvc.service`

```ini
[Service]
ExecStart=/usr/bin/python3 -m http.server 8082
User=root
```

The service serves a static directory on a high port.

## Answer before fixing

1. Which two lines give it more privilege than it needs?
2. What could a bug in `http.server` do as root that it could not do as a service
   user?
3. Rewrite the `[Service]` section with the minimum privilege. Include the user,
   the port, and one hardening option.

## Fix and verify

Write `fixed.service` in the same directory. Check it with:

```bash
systemd-analyze verify /tmp/linux-security-lab/04-break-it/03-service-as-root/fixed.service
```

(If `systemd-analyze` is unavailable, read the file back and justify each line.)

<details><summary>Reveal the expected end state</summary>

```ini
[Service]
User=svcapp
Group=svcapp
WorkingDirectory=/srv/www
ExecStart=/usr/bin/python3 -m http.server 8082 --bind 127.0.0.1
NoNewPrivileges=yes
PrivateTmp=yes
ProtectSystem=strict
ReadWritePaths=/srv/www
```

Port 8082 needs no capability. A read-only static server needs no root. `User=root`
and the default root group are removed.

</details>
