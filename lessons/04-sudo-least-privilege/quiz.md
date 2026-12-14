# Quiz — Lesson 04

1. What is the difference between `sudo command` and `sudo -i`?
2. In `alice ALL=(root) NOPASSWD: /usr/bin/id`, what do `ALL`, `(root)`, and
   `NOPASSWD` mean?
3. Why must sudoers be edited with `visudo` and not a normal editor?
4. A service needs to bind port 443. Name the least-privilege option that avoids
   running it as root.
5. What does `NoNewPrivileges=yes` prevent?

## Answers

<details><summary>Show answers</summary>

1. `sudo command` runs one command with elevated identity and returns. `sudo -i`
   starts an interactive login shell **as root**, so every later command in that
   shell is root until you exit.
2. `ALL` is the host the rule applies to (here, any host). `(root)` is the user the
   command may run as. `NOPASSWD` means no password prompt for that command.
3. A syntax error can make `sudo` refuse to run, locking you out of administration.
   `visudo` validates a temporary copy before replacing the real file.
4. Give the binary `CAP_NET_BIND_SERVICE` (`setcap cap_net_bind_service=ep`) or use a
   systemd socket unit that binds the port as root and passes the socket to an
   unprivileged service.
5. It stops the process (and its children) from gaining privileges through setuid
   binaries or file capabilities. It does not remove privileges the process already
   has.

</details>
