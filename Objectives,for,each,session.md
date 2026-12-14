# **Week 1 — Linux & Systems Engineering**

## **Five-session learning objectives**

The objective of this week is to develop operational competence: you should be able to inspect a Linux system, understand its behaviour, diagnose failures and automate routine system checks.

Each session has a specific learning objective, expected knowledge, practical outcome and completion criteria. The sessions build toward your final Linux System Health Report.

**Expected commitment:** Approximately 2–3 hours per session, including study, experimentation and documentation.

## **Session 01 — Linux Kernel & Systems Architecture**

Foundation

Monday

**Objective:** Understand what happens underneath the Linux commands and applications you use every day.

**Topics to understand:**

- What the Linux kernel is and why it exists.
- The relationship between hardware, kernel space and user space.
- How system calls allow applications to interact with the kernel.
- Processes versus threads; process creation and termination.
- What kernel maintainers actually do: reviewing patches, maintaining subsystems, handling regressions and coordinating releases.
- An introduction to concurrency and RCU (Read-Copy-Update), a synchronization technique used in the Linux kernel.

**Practical work:**\
Run these commands and investigate their output:

```
uname -a
lscpu
lsmem
ps aux
pstree -p
cat /proc/cpuinfo
cat /proc/meminfo
```

**Expected outcome:** You can explain how a user-space program interacts with the kernel and distinguish a process from a thread.

**Completion test:** Explain what happens conceptually when you execute a command in your terminal, from shell execution to process creation and CPU scheduling.

**Primary learning resource:** [Paul E. McKenney — Linux Kernel Developer and Maintainer](https://www.linuxfoundation.org/webinars/my-life-as-a-linux-kernel-developer-and-maintainer-with-paul-e.-mckenney?utm_source=chatgpt.com)

## **Session 02 — Linux Security & System Integrity**

Security foundations

Tuesday

**Objective:** Understand how Linux protects system resources and how security mechanisms help maintain system integrity.

**Topics to understand:**

- Linux users, groups and permission models.
- Ownership, file permissions and `sudo`.
- The principle of least privilege (granting only the permissions necessary).
- File integrity and why unauthorized modifications matter.
- Kernel security fundamentals.
- The role of security-focused kernel maintainers.
- Introduction to Linux security mechanisms such as capabilities, namespaces and mandatory access control.

**Practical work:**

```
id
groups
ls -l
stat /etc/passwd
getfacl /etc/passwd
sudo -l
```

Investigate:

- Why can one user read a file while another cannot?
- What is the difference between `sudo` and logging in as root?
- Why should services avoid running with root privileges?

**Expected outcome:** You can inspect permissions, explain access decisions and identify unnecessary privilege.

**Completion test:** Given a file with incorrect ownership or permissions, identify the security problem and propose the minimum required correction.

**Primary learning resource:** [Mimi Zohar — Linux Kernel Developer and Maintainer](https://www.linuxfoundation.org/webinars/my-life-as-a-linux-kernel-developer-and-maintainer-with-mimi-zohar-0?utm_source=chatgpt.com)

## **Session 03 — Linux Service Management & Troubleshooting**

Operational skills

Wednesday

**Objective:** Independently investigate why a Linux service or network connection is failing.

**Topics to understand:**

- What `systemd` does and how it manages services.
- Units, service states and dependencies.
- Starting, stopping, restarting and enabling services.
- How Linux records system and application logs.
- How to interpret error messages and exit codes.
- Basic networking diagnosis: IP addresses, ports, DNS and connectivity.

**Practical work:**

```
systemctl --failed
systemctl status <service>
systemctl list-units --type=service
journalctl -b
journalctl -u <service>
ip addr
ip route
ss -tulpn
```

Perform a controlled troubleshooting exercise:

1. Select a non-critical service.
2. Stop it.
3. Investigate its status.
4. Examine its logs.
5. Restart it.
6. Verify that it works.

Do not experiment with critical system services.

**Expected outcome:** You can use service status, logs and networking tools to narrow down the cause of a failure.

**Completion test:** Diagnose a deliberately stopped service and explain the evidence that led you to your conclusion.
https://www.youtube.com/watch?v=7w2yqhsc04w
https://www.youtube.com/watch?v=0dG3vUYt7Uk
https://www.youtube.com/watch?v=Kzpm-rGAXos

## **Session 04 — Linux Performance & Resource Diagnostics**

Performance engineering

Thursday

**Objective:** Understand how Linux allocates system resources and investigate performance bottlenecks.

**Topics to understand:**

- CPU utilization, load average and scheduling.
- Physical memory, virtual memory, cache and swap.
- Disk capacity versus disk I/O performance.
- Process states and resource consumption.
- Identifying resource-intensive processes.
- The difference between high CPU utilization and high system load.
- Basic performance investigation methodology.

**Practical work:**

```
top
htop
free -h
vmstat 1
df -h
du -sh ~/*
ps aux --sort=-%cpu
ps aux --sort=-%mem
```

Conduct two experiments:

1. Identify the processes consuming the most CPU and memory.
2. Run a controlled workload and observe how resource usage changes.

**Expected outcome:** You can interpret basic system metrics and distinguish CPU, memory and storage-related problems.

**Completion test:** Given a system experiencing slow performance, identify which resource is likely responsible and justify your diagnosis using command output.

https://www.youtube.com/watch?v=LtMc9P7a59c
https://www.classcentral.com/classroom/youtube-understanding-linux-system-performance-the-top-command-270540

## **Session 05 — Bash Scripting & Linux System Automation**

Final deliverable

Friday

**Objective:** Automate routine Linux administration tasks using Bash.

**Topics to understand:**

- Variables and environment variables.
- Command substitution.
- Conditional statements (`if`, `else`).
- Loops and functions.
- Exit codes and error handling.
- Input/output redirection and pipes.
- Executable permissions and script execution.
- Combining Linux commands into reusable automation.

https://www.youtube.com/watch?v=tK9Oc6AEnR4
https://www.youtube.com/watch?v=iVg6K2tub3w

**Practical work:**

Build a Bash-based Linux System Health Report.

Your script should collect:

| Metric    | Information                                     |
| --------- | ----------------------------------------------- |
| System    | Hostname, kernel version and uptime             |
| CPU       | CPU information and top CPU-consuming processes |
| Memory    | Total, used and available memory                |
| Storage   | Disk usage across mounted filesystems           |
| Processes | Top memory-consuming processes                  |
| Timestamp | Date and time of report generation              |

Save the report to a text file.

Example:

```
./system-health.sh
```

Expected output:

```
========== SYSTEM HEALTH REPORT ==========

Hostname: ...
Kernel: ...
Uptime: ...

========== CPU INFORMATION ==========

...

========== MEMORY USAGE ==========

...

========== DISK USAGE ==========

...

========== TOP PROCESSES ==========

...
```

**Expected outcome:** You can combine Linux utilities into a working administrative script rather than manually executing every command.

**Completion test:** Your script must execute successfully, generate a readable report and handle at least one possible failure appropriately.

# **Weekly assessment and final deliverable**

Saturday is for catching up, debugging your script and consolidating your knowledge. Sunday is for assessment.

**What you must have by the end of Week 1**

1. **Kernel understanding:** Explain the relationship between applications, system calls and the kernel.
2. **Security understanding:** Inspect and correct Linux permissions safely.
3. **Troubleshooting capability:** Diagnose a service or networking failure using evidence.
4. **Performance investigation:** Identify a CPU, memory or storage bottleneck.
5. **Automation:** Produce a working Bash system-health report.

# **Final project**

**Linux System Health & Troubleshooting Toolkit**

Your Git repository should contain:

```
linux-systems-week1/
├── system-health.sh
├── reports/
│   └── system-health.txt
├── troubleshooting/
│   └── incident-report.md
└── README.md
```

The incident report should document the problem, diagnostic commands, evidence, root cause and corrective action.

## **How I will evaluate you**

I will assess each session on three dimensions:

- **Technical understanding:** Can you explain the mechanism, not just memorize commands?
- **Practical execution:** Can you perform the task independently?
- **Engineering reasoning:** Can you interpret evidence and defend your conclusions?

You have already confirmed Session 01 as completed in your tracker. I will retain that confirmation, but we still need to evaluate your understanding before considering the session fully passed.

**My recommendation:** Since you use Omarchy on Arch Linux, perform the labs on your actual machine. Keep a Git repository for your notes, commands, experiments and troubleshooting evidence. This will become a useful engineering portfolio artifact, not just study notes.
