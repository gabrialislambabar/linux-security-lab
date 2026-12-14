# External practice repos

Read this before running anything from a clone. You are responsible for what you
execute. None of these projects is run automatically by this lab.

Cloned at the commits shown, with `--depth 1`.

## linuxupskillchallenge

- Source: https://github.com/livialima/linuxupskillchallenge
- Commit: `e0abf6d`
- Licence: **CC BY 4.0** (`LICENSE`, copyright 2012-2019 Steve Brorens)
- What it teaches: 20 days of Linux server administration from the command line:
  files and permissions, users, processes, services, logs, networking, packages.
- Use it for: Lessons 02, 05, and 07 as extra reading. The `docs/` folder is the
  course; `docs/01.md` onward.
- Do **not** run its cloud/VPS setup instructions. They are written for a remote
  server you own, not this machine.
- `pdf.sh` builds a PDF and is not needed here.

## introduction-to-bash-scripting

- Source: https://github.com/bobbyiliev/introduction-to-bash-scripting
- Commit: `4c2bce5`
- Licence: **MIT** (`LICENSE`)
- What it teaches: Bash from variables and arguments through conditionals, loops,
  functions, and practical automation.
- Use it for: Lesson 09. Read `ebook/` (Markdown/HTML) instead of treating the
  example scripts as something to execute blindly.
- The `scripts/` folder is example material. Read a script before running it; none
  is needed to complete the labs.

## ostep-homework

- Source: https://github.com/remzi-arpacidusseau/ostep-homework
- Commit: `afb36ca`
- Licence: **none declared** (GitHub API reports `license: null`). Default copyright
  applies: use it for personal study only and do not redistribute it.
- What it teaches: simulators for the OSTEP chapters — processes and scheduling
  (`cpu-intro/process-run.py`, `cpu-sched/`), the process API (`cpu-api/`), threads
  and concurrency (`threads-api/`, `threads-bugs/`), and file systems.
- Use it for: Lesson 01. These are Python simulators; they do not touch the kernel.
  Start with:
  ```bash
  cd external/ostep-homework/cpu-intro
  python3 process-run.py -h
  ```
- No system changes, but read the `README.md` next to each simulator first.

## Not cloned

- **OverTheWire Bandit** (https://overthewire.org/wargames/bandit/): an SSH
  wargame, not a git repo. It teaches shell basics, `find`, file properties, grep,
  cron. Nothing on your machine changes. Optional extra practice.

## Before running anything

1. Open the script and read it.
2. Check for `sudo`, `curl | bash`, package installs, and writes outside `/tmp`.
3. If it needs root, do not run it on this host. Use the container:
   ```bash
   ./bin/sandbox.sh shell
   ```
4. When in doubt, skip it. The built labs cover the same ground.
