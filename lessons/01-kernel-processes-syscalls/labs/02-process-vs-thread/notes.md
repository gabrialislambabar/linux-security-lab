
## Predict

Write your answers in `notes.md` before running anything:

1. A Python program starts four worker threads. How many rows will `ps -eLf` show for it —
   one, four, or five?
   ANS: If python program starts four worker threads, it should make a process ID for four different things. But if the threads originate from 1 program then maybe 1 row will be shown. I would say that if each single process within a process if it is shown as PID then it will show 4 of those threads and the program iself as well. Making a total of 5.
2. How many PIDs will `ls /proc/<pid>/task` list?
   ANS: It may list all the pid's of the things that are running in the proc/. Or maybe it may display pid's of task. since we have written proc/<pid>/task and nothing is written extra so i can't ignore the word task. I presume that it is to narrow down the pid's that we want.
3. If two threads write into the same variable, do they see each other's writes? Do two
   separate processes?
   They will do their won seperate processes and i don't think they can see each other's writes. Now i don't understand the word itself of see eachother's writes. But to look at eachother's data, that would not be true becaues the pid command doesn't do that. And yes they will most likely have 2 seperate processes because that is how a processes are assigned pid. each process has a different pid, but here we are not talking about seperate pid but seperate process. They should do seperate process. But since a single variable is used, the twwo processes belong to that same variable.
4. What will `pstree -p <pid>` draw for a multi-threaded process: extra child processes, or
   something in braces?
   A tree should draw out all the pid'. -p is going to makeit look prettty. And all the pid's will be written in rows. And for a multi thread process, the child are going to be mentioned in the rows too.


### 2 Start the bash thread process
~ ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 226359

~ ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 226442

### 3. Remember the PID in a shell variable

No output was provided, thus, PID is now $P. I did omarchy's btop but i couldn't a changelike the pid's have changed. I don't know how is that going to affect PID's.


Even when i tried to verify, i don't see any changes. 
""""""""
…/labs/02-process-vs-thread main ❯ bash /tmp/linux-security-lab/01-02-process-vs-thread/start.sh
started pid 242205

…/labs/02-process-vs-thread main ❯ P=$(cat /tmp/linux-security-lab/01-02-process-vs-thread/threads.pid)

…/labs/02-process-vs-thread main ❯ echo "$P"
242205

…/labs/02-process-vs-thread main ❯
""""""""

### 4. Threads share one PID

…/labs/02-process-vs-thread main ❯ ps -Lf -p "$P"
UID          PID    PPID     LWP  C NLWP STIME TTY          TIME CMD
gabrial   242205    1113  242205  0    5 06:20 pts/2    00:00:00 python3 threads.py
gabrial   242205    1113  242207  0    5 06:20 pts/2    00:00:00 python3 threads.py
gabrial   242205    1113  242208  0    5 06:20 pts/2    00:00:00 python3 threads.py
gabrial   242205    1113  242209  0    5 06:20 pts/2    00:00:00 python3 threads.py
gabrial   242205    1113  242210  0    5 06:20 pts/2    00:00:00 python3 threads.py


