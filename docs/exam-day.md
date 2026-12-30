# Exam Day Tips

A few habits that save marks. None of these are exam questions.

1. **Read every task first.** Start with the ones you're sure about, and note any that depend on another task.
2. **Can't log in to a system? Fix that first.** Nothing else on it can be done until you can.
3. **Copy names exactly.** Users, paths, sizes and hostnames. `doc_back.tar.gz` is not `doc_backup.tar.gz`.
4. **Check each task before you move on.** No error doesn't mean it's right. Made a user? Log in as them.
5. **Make every change permanent.** `systemctl enable --now`, `firewall-cmd --permanent` then `firewall-cmd --reload`, `setsebool -P`, `/etc/fstab`.
6. **Take care with `/etc/fstab`.** A wrong line can stop a system from booting. After editing it, run `findmnt --verify`, `mount -a`, and `swapon -a` if you added swap.
7. **Leave SELinux enforcing.** Fix the label, port or boolean instead.
8. **Forgot an option? Use `man`.** `man -k keyword` finds the page, and many have examples near the end.
9. **Stuck for 10 minutes? Move on** and come back later.
10. **Reboot after the storage and boot tasks**, while you still have time to fix a problem.
11. **Keep the last 20 minutes** to reboot every system and check your work again.

## 10 Mistakes to Avoid

| Mistake | Do this instead |
|---|---|
| Can't reset the root password | Practise it until you can do it without notes |
| Spending too long on one task | Skip it and come back later |
| Not studying from the exam objectives | Go through the official list, line by line |
| Not rebooting to test your work | Reboot, then check every task again |
| Ignoring man pages | Open the page, then type `/keyword` to search it |
| Only reading and watching | Do every task yourself on a VM |
| Forgetting `podman login` (RHEL 9 only) | If an image needs a login, log in before you pull it |
| Forgetting SELinux and the firewall | Check both when a service works locally but not from outside |
| Not enabling services at boot | Use `systemctl enable --now` |
| Not knowing the exam environment | Read Red Hat's exam pages before the day |

[![Watch](https://img.shields.io/badge/Watch-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=j7F3kwfEZLc) I explain each one here: [10 RHCSA mistakes to avoid](https://www.youtube.com/watch?v=j7F3kwfEZLc)

## After the Last Reboot

| Check | Command |
|---|---|
| Hostname and IP | `hostnamectl`, `ip a` |
| Mounts and swap | `df -h`, `swapon --show` |
| Anything that failed to start | `systemctl --failed` |
| Your services | `systemctl status name` |
| Firewall | `firewall-cmd --list-all` |
| SELinux | `getenforce` |

**Taking it at home?** You boot your computer from a live USB, which you make with Red Hat's download. It has a compatibility test on it.

- **Before you book:** run the test. Don't book until your computer passes.
- **A few days before the exam:** run it again, on the same computer and network, at the same time of day as your exam.

The setup guide and requirements are on Red Hat's [remote exam page](https://access.redhat.com/community/learn/remote-exams).

**Didn't pass?** Watch [what to do next](https://www.youtube.com/watch?v=0ZYJFrA90FU): how to read your score report, the common mistakes, and a plan for your retake.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
