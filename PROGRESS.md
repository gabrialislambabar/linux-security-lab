# Progress

Tick a box only when you can pass the test **and** explain it without notes.
`Test` points at the lab whose `CHECK.md` proves the outcome.

## Lesson 01 — Kernel, processes, syscalls
- [ ] I can inventory kernel/CPU/memory and say which values are hardware vs kernel-reported. — `labs/01-inventory`
- [ ] I can distinguish a process from a thread and show both. — `labs/02-process-vs-thread`
- [ ] I can trace a command to `execve`/`clone` with `strace`. — `labs/03-syscall-trace`
- [ ] I can describe how a kernel security bug reaches maintainers and write a minimal report. — `labs/04-kernel-bug-report`

## Lesson 02 — Identity and permission bits
- [ ] I can read `id`/`groups` and explain real vs effective UID and supplementary groups. — `labs/01-who-am-i`
- [ ] I can read `ls -l`/`stat` and compute the access decision for owner, group, other. — `labs/02-mode-bits`
- [ ] I can predict new-file permissions from `umask` and choose a safe umask. — `labs/03-umask-defaults`
- [ ] I can explain setuid/setgid/sticky and find them. — `labs/04-special-bits`

## Lesson 03 — ACLs and path resolution
- [ ] I can read `getfacl` and explain the mask and effective rights. — `labs/01-getfacl-read`
- [ ] I can grant the minimum ACL to one extra user without changing group/other. — `labs/02-setfacl-minimum`
- [ ] I can use `namei -l` to find the first parent directory that blocks access. — `labs/03-namei-blocker`
- [ ] I can explain how the mask silently changes effective rights. — `break-it/03-mask-surprise`

## Lesson 04 — sudo and least privilege
- [ ] I can explain sudo vs root and read `sudo -l`. — `labs/01-sudo-vs-root`
- [ ] I can write a minimal sudoers rule with `visudo` and validate it. — `labs/02-sudo-l-and-sudoers`
- [ ] I can run a service as a dedicated unprivileged user. — `labs/03-dedicated-service-user`
- [ ] I can replace root with a capability or systemd sandbox options. — `labs/04-capability-instead-of-root`, `labs/05-systemd-hardening`

## Lesson 05 — Integrity and verification
- [ ] I can build a hash baseline and detect a change that preserves size and mtime. — `labs/01-hash-baseline`, `labs/02-detect-tamper`
- [ ] I can distinguish integrity from authenticity and verify a signature. — `labs/04-signatures-and-ima`
- [ ] I can check installed package files against the package database. — `labs/03-package-file-check`
- [ ] I can explain IMA/EVM and show whether measurement is active without changing it. — `labs/04-signatures-and-ima`

## Lesson 06 — Capabilities, namespaces, LSMs
- [ ] I can enumerate and decode process and file capabilities. — `labs/01-capability-surface`
- [ ] I can create an unprivileged user namespace where UID 0 is not host root. — `labs/02-userns-unshare`
- [ ] I can inspect PID, mount, net, and UTS namespaces. — `labs/03-namespace-map`
- [ ] I can show which LSMs are active and in what mode, and explain DAC vs MAC. — `labs/04-lsm-status`

## Lesson 07 — Services and troubleshooting
- [ ] I can read unit state, `ExecStart`, user, and dependencies. — `labs/01-unit-anatomy`
- [ ] I can use journal evidence to find the failure cause and exit code. — `labs/02-logs-as-evidence`
- [ ] I can map a listening socket to its process and route. — `labs/03-network-ports`
- [ ] I can diagnose and repair a broken user service without sudo. — `labs/04-break-fix-service`

## Lesson 08 — Performance diagnostics
- [ ] I can distinguish CPU utilization from load average. — `labs/01-cpu-vs-load`
- [ ] I can interpret free vs available vs cache and swap. — `labs/02-memory-cache-swap`
- [ ] I can distinguish disk capacity from disk I/O saturation. — `labs/03-disk-capacity-vs-io`
- [ ] I can run a controlled workload under cgroup limits and pick the bottleneck. — `labs/04-controlled-workload`

## Lesson 09 — Bash automation
- [ ] I can use variables, substitution, conditionals, and loops with quoted expansions. — `labs/01-variables-loops`
- [ ] I can handle exit codes and failures. — `labs/02-exit-codes`
- [ ] I can combine redirection and pipes into a report. — `labs/03-pipes-redirection`
- [ ] I can deliver `system-health.sh` with all six sections and one failure path. — `labs/04-health-report`

## Capstone
- [ ] I can find every planted ownership/permission problem. — `capstone/self-check.sh`
- [ ] I can explain the concrete risk of each problem. — `capstone/templates/explain.md`
- [ ] I can apply the minimum fix, not a blanket `chmod 777` or `chown -R`. — `capstone/self-check.sh`

## Completion test (Week 1)
- [ ] Explain shell → `execve` → process → scheduler without notes.
- [ ] Correct an unsafe file's owner/mode and justify the minimum change.
- [ ] Diagnose a stopped/failing service from `systemctl` and journal evidence.
- [ ] Identify a CPU, memory, or I/O bottleneck from two cited measurements.
- [ ] Produce a working `system-health.sh` report with one handled failure.
