# Quiz — Lesson 06

1. What is the difference between the permitted and effective capability sets?
2. Does holding `CAP_NET_BIND_SERVICE` make a process root? Why not?
3. Inside `unshare -Ur`, you are UID 0. What is your UID on the host?
4. What does a PID namespace isolate, and what does it not fix about `/proc`?
5. Name the LSM that is always present, and one that provides mandatory access
   control.

## Answers

<details><summary>Show answers</summary>

1. Permitted is what the process may use; effective is what the kernel actually
   checks right now. A process can have a capability permitted but not effective.
2. No. Root is UID 0 plus a broad set of capabilities; one capability grants one
   specific check, and the process keeps its normal UID.
3. Your real host UID (for example 1000). The namespace maps 0 inside to that UID
   outside.
4. It gives the process its own PID numbering and hides other processes from signals
   and `/proc` lookups. It does not remount `/proc`; without `--mount-proc`, tools can
   still see the host's old `/proc` view.
5. `capability` is always present. AppArmor or SELinux (or Landlock/Smack) provides
   MAC; IMA/EVM provide integrity.

</details>
