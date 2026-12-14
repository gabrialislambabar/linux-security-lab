# CHECK — Lab 04

Pass = every box is true.

| # | Check | Expected | If you see something else |
|---|---|---|---|
| 1 | Before `setcap` | `getcap` prints nothing | A capability already present means a previous run leaked; remove with `setcap -r` |
| 2 | Without capability | `PermissionError: [Errno 13]` and exit `1` | `bound port 80` means something already grants the power |
| 3 | With capability | `getcap` shows `cap_net_bind_service=ep` | No output: setcap failed silently; re-run as root |
| 4 | After `setcap` | Alice's run prints `bound port 80`, exit `0` | Still denied: run the copied binary and check the path |
| 5 | After removal | The denial returns | Capability still listed: `setcap -r` did not run |
| 6 | `=ep` explained | permitted + effective sets | "It enables it" without naming the sets is incomplete |
| 7 | File ownership risk | You state that a writable cap file lets another user inherit the capability | Missing this fails the least-privilege outcome |
| 8 | Cleanup | No capability, path removed | A leftover file with a capability is a real risk |

## Explain-it-back rubric

A pass mentions: the capability is attached to the executable, not the user; the
process still has alice's UID; `=ep` means permitted and effective; and the binary
must be root-owned and non-writable, or the capability can be stolen.
