# 06 - Deploy, Configure, and Maintain Systems

All tasks on node1, as root.

## In Plain Words
- **cron** runs a job again and again on a schedule. **at** runs it once.
- A **repository (repo)** is where `dnf` gets its packages. The files in `/etc/yum.repos.d/` tell it where to look.
- **chrony** keeps the server's clock right by asking a time server.
- **GRUB** is the first menu you see at boot. It starts Linux.
- A **systemd timer** also runs jobs on a schedule. The timer says when, and a service with the same name says what.

## Task 1: Cron & at
- 1.1 Create a cron job for user `hadoga` that runs `logger "RHCSA Playlist Now Available"` every 2 minutes.
- 1.2 Use `at` to write `This job ran from at` to `/at-files/at.txt` in 2 minutes.

## Task 2: Repositories
- 2.1 Configure these repos:
   - BaseOS: `http://repo.rhcsa.home/repo/BaseOS/`
   - AppStream: `http://repo.rhcsa.home/repo/AppStream/`

Check they show up with `dnf repolist`. In the exam the repo server is provided. In this lab the repos only need to work if you built the optional `repo` VM.

## Task 3: Chrony
- 3.1 Configure chrony to sync with `server.rhel.com`.

This server doesn't exist in the lab, so chrony won't actually sync. Check that it's listed with `chronyc sources`.

## Task 4: GRUB
- 4.1 Set `GRUB_TIMEOUT=10` and `GRUB_TIMEOUT_STYLE=hidden`, and add `quiet` to `GRUB_CMDLINE_LINUX`.
- 4.2 Apply the changes.

## Extra practice (no video)

## Task 5: Systemd Timer
- 5.1 Create the script `/usr/local/bin/disk-report.sh`. It appends the date and the disk usage of `/` to `/var/log/disk-report.log`. Make it executable.
- 5.2 Create a service called `disk-report.service` that runs the script.
- 5.3 Create a timer called `disk-report.timer` that runs the service every day at 02:30. If the server is off at 02:30, the run must happen when it next boots.
- 5.4 Enable the timer so it survives a reboot, and check when it runs next.
- 5.5 Change the timer to run every 15 minutes.

## Task 6: Boot Target
- 6.1 Show the default boot target.
- 6.2 Make node1 boot into the graphical target.
- 6.3 Change it back to the multi-user target, then switch to it now, without a reboot.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
