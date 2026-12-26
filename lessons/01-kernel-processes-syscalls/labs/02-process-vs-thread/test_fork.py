#!/usr/bin/env python3
"""
Safe demonstration of os.fork() creating 4 child processes.
Intended for inspecting PID, PPID, LWP, and pstree without risking a fork bomb.
"""

import os
import sys
import time

NUM_CHILDREN = 4
SLEEP_SECONDS = 30


def main() -> None:
    parent_pid = os.getpid()
    child_pids = []

    print(f"Parent started with PID: {parent_pid}")

    for i in range(NUM_CHILDREN):
        pid = os.fork()

        if pid == 0:
            # --- Child process ---
            # Sleep briefly so you have time to run `ps -eLf` and `pstree`,
            # then immediately exit so this child NEVER forks again.
            time.sleep(SLEEP_SECONDS)
            os._exit(0)
        else:
            # --- Parent process ---
            child_pids.append(pid)

    print(f"Spawned {len(child_pids)} child processes: {child_pids}")
    print("\nRun these commands in another terminal within "
          f"{SLEEP_SECONDS} seconds to inspect:")
    print(f"  ps -eLf | grep {parent_pid}")
    print(f"  pstree -p {parent_pid}")
    print("\nWaiting for children to finish cleanly...")

    # Wait for all children so no zombie processes are left behind
    for _ in child_pids:
        os.wait()

    print("All child processes exited cleanly. Done!")


if __name__ == "__main__":
    main()
