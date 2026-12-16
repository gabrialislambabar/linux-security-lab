
Write your answers in `notes.md` first:

1. You type `strace ... bash -c 'ls'`. How many `execve` calls will appear: one, two, or
   three? Which program is loaded by each?
   ANS: I don't know about this myself. I think i will know it by practicing.
2. Where does `clone` fit in? Does `ls` need it, or does `bash`?
  ANS: I don't know about clone either
3. The traced shell exits with status `0`. Which syscall collected that status?
    ANS: I don't know what syscall does nor what it means so, i think after studying it, i will understand it.
4. What changes if you drop `-f` from the command?
    ANS: I don't know what -f does. I know -p makes output pretty print but -f i don't know but i have a gut thought that it is relevent to output. I think this maybe due to C++.

### 1. setup

/labs/03-syscall-trace main ? ❯ ./setup.sh
strace is not installed, and this lab cannot run without it.

Install it yourself, then run ./setup.sh again:

  sudo pacman -S strace


…/labs/03-syscall-trace main ? ✗ ./setup.sh
Lab directory: /tmp/linux-security-lab/01-03-syscall-trace
strace found at: /usr/bin/strace
Created /tmp/linux-security-lab/01-03-syscall-trace/commands.txt

Run these one at a time (the first one is the important one):
  strace -f -e trace=execve,clone,wait4 bash -c 'ls'
  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('
  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'
  strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'

…/labs/03-syscall-trace main ? ❯ strace -f -e trace=execve,clone,wait4 bash -c 'ls'
execve("/usr/bin/bash", ["bash", "-c", "ls"], 0x7ffeb95a9938 /* 218 vars */) = 0
execve("/usr/bin/ls", ["ls"], 0x5622a4126c00 /* 218 vars */) = 0
CHECK.md  cleanup.sh  notes.md	setup.sh  steps.md
+++ exited with 0 +++

…/labs/03-syscall-trace main ? ❯  strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -c 'execve('
2

…/labs/03-syscall-trace main ? ❯ strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'

…/labs/03-syscall-trace main ? ✗ strace -f -e trace=execve,clone,wait4 bash -c 'ls' 2>&1 | grep -E 'clone|wait4'

…/labs/03-syscall-trace main ? ✗ strace -f -e trace=execve,clone,wait4 bash -c 'ls' | cat'
∙
∙
∙
∙ ^C

…/labs/03-syscall-trace main ? ✗

`I got 4 commands to execute. The first one's output, i want to understand it but I need guidance and knowledge so i can understand them.
And for the last 2 commands, i don't see any output. I don't know why that is. But that output is there with nothing. And i see a cross after my location. At first there was a dot. But now i see a cross. I want to know why is that there.`


### The trace

`I don't see any clone line. Why? Is my command correct? I will run step 6 to see the whether i see the clone or not? And for step 2, i was given command not found, install strace. I ran the step 6 command and I see that I can write on lines. It's like <i can write whatever i want. Just like editing notes. Now what is happening here.`

### 4. Count the execve calls

`I got 2, this is right command.`

### 5. The two lines that matter

`I don't see any output at all`

### 6. Force a real child
…/labs/03-syscall-trace main ? ✗ timeout 5s strace -f -e trace=execve,clone,wait4 bash -c 'ls | cat'
echo "exit=$?"
execve("/usr/bin/bash", ["bash", "-c", "ls | cat"], 0x7fff5e187e08 /* 218 vars */) = 0
clone(child_stack=NULL, flags=CLONE_CHILD_CLEARTID|CLONE_CHILD_SETTID|SIGCHLDstrace: Process 249013 attached
, child_tidptr=0x7fc9aa312e50) = 249013
[pid 249008] clone(child_stack=NULL, flags=CLONE_CHILD_CLEARTID|CLONE_CHILD_SETTID|SIGCHLDstrace: Process 249014 attached
, child_tidptr=0x7fc9aa312e50) = 249014
[pid 249008] wait4(-1 <unfinished ...>
[pid 249013] execve("/usr/bin/ls", ["ls"], 0x5642cf527c00 /* 218 vars */ <unfinished ...>
[pid 249014] execve("/usr/bin/cat", ["cat"], 0x5642cf527c00 /* 218 vars */ <unfinished ...>
[pid 249013] <... execve resumed>)      = 0
[pid 249014] <... execve resumed>)      = 0
CHECK.md
cleanup.sh
notes.md
setup.sh
steps.md
[pid 249014] +++ exited with 0 +++
[pid 249013] +++ exited with 0 +++
<... wait4 resumed>, [{WIFEXITED(s) && WEXITSTATUS(s) == 0}], 0, NULL) = 249014
wait4(-1, [{WIFEXITED(s) && WEXITSTATUS(s) == 0}], 0, NULL) = 249013
--- SIGCHLD {si_signo=SIGCHLD, si_code=CLD_EXITED, si_pid=249014, si_uid=1000, si_status=0, si_utime=0, si_stime=0} ---
wait4(-1, 0x7ffe7a119214, WNOHANG, NULL) = -1 ECHILD (No child processes)
+++ exited with 0 +++
exit=0

`This showed up the output. by putting timeout and echo command`
