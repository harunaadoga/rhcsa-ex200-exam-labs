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

## After the Last Reboot

| Check | Command |
|---|---|
| Hostname and IP | `hostnamectl`, `ip a` |
| Mounts and swap | `df -h`, `swapon --show` |
| Anything that failed to start | `systemctl --failed` |
| Your services | `systemctl status name` |
| Firewall | `firewall-cmd --list-all` |
| SELinux | `getenforce` |

**Taking it at home?** Run Red Hat's compatibility test 2 to 3 days before, on the same computer and network. See the [remote exam page](https://www.redhat.com/en/services/certification/remote-exams).

**Didn't pass?** Watch [what to do next](https://www.youtube.com/watch?v=0ZYJFrA90FU): how to read your score report, the common mistakes, and a plan for your retake.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
