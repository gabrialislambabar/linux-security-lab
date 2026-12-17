
Write your answers in `notes.md` before you open the template:

1. Which single field, if missing, gets a report **deleted without a reply**?
    ANS: I don't know it yet
2. "Latest mainline" — is that an acceptable affected version? Why not?
    ANS: I don't think so, because the word lateest machine means nothing much since i am using my device and i don't see any other machine in it oe connected to it that would mean to say latest machine,
3. What is the difference between a normal bug and a security bug, in one sentence?
A security bug shows vulnerability in performance or code.
4. If you are not sure whether the issue is security-relevant, where do you send it?
  ANS: to a linux master or post on linux community.


### 3. Read template

The number 5, i can't guess it. But the number 9: I can guess it is wanting to know if a bug exist then why it exist and if it doesn't exist then why not.


…/labs/04-kernel-bug-report main ? ✗ cat /tmp/linux-security-lab/01-04-kernel-bug-report/report.md
# Kernel bug report — unshare -Ur id fails on 6.12.3

Status: PRIVATE DRAFT — this file stays in /tmp and is never sent anywhere.

## 1. Affected version(s)
Linux 6.12.3 is affected. Linux 6.11.7 is known good.

## 2. Reproducer
1. Boot Linux 6.12.3.
2. Run: unshare -Ur id
3. Record the exact error or output.

## 3. Expected behaviour
Creating a user namespace should succeed; expected output: [use the scenario's expected output].

## 4. Actual behaviour
The command fails on Linux 6.12.3; actual output: [copy the exact error from scenario.md].

## 5. Bisect
Not bisected. Linux 6.11.7 is good and Linux 6.12.3 is affected.

## 6. Conditions
Architecture, configuration, sysctls, command line, hardware, and timing: not provided in the scenario.

## 7. Suspected location (optional)
Not identified.

## 8. Suggested fix (optional)
[Delete this section unless you have a tested patch.]

## 9. Is this a security bug?
Not established from the available information. The scenario does not show that the failure crosses a trust boundary or lets one user gain another user's privileges.

## 10. Who would I send this to?
For this exercise, identify the affected subsystem maintainers and the kernel security team as the private-report recipients. A public message would omit private disclosure details and any exploit-enabling reproducer until disclosure is coordinated.


I compared it with the linux kernel security bug report. And it resembles them. I'm glad I worked on it.
