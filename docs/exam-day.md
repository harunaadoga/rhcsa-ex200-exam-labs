# Exam Day Tips

A few habits that save marks. None of these are exam questions.

1. **Read every task first.** Then start with the ones you're sure about.
2. **Can't log in to a system? Fix that first.** Nothing else on it can be done until you can.
3. **Take care with storage.** A wrong line in `/etc/fstab` can stop a system from booting. After editing it, run `mount -a` and `findmnt --verify`. Both should finish without errors.
4. **Make every change permanent.** `systemctl enable`, `firewall-cmd --permanent`, `semanage`, `/etc/fstab`. Red Hat requires every change to survive a reboot without you touching it.
5. **Leave SELinux enforcing.** Fix the label, port or boolean instead.
6. **Use `man` when you forget an option.** `man -k keyword` finds the right page, and `/usr/share/doc` has examples.
7. **Stuck for more than 10 minutes? Move on** and come back at the end.
8. **Reboot every system before time runs out**, then check your work again.

**Didn't pass?** Watch [what to do next](https://www.youtube.com/watch?v=0ZYJFrA90FU): how to read your score report, the common mistakes, and a plan for your retake.
