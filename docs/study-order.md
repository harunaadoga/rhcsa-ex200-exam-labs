# RHCSA Study Order (Recommended)

**New to Linux?** Do [this page](./new-to-linux.md) first.

[![Watch](https://img.shields.io/badge/Watch-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=Wd2gson1Jus) [How I passed the RHCSA](https://www.youtube.com/watch?v=Wd2gson1Jus)

This is the order I recommend. Already know a topic? Do its lab to check, then move on.

Go at your own pace. Some people need a few months, some need a year. It depends on your Linux experience and how much time you have.

| Step | Do this | Move on when you can do this without notes |
|---|---|---|
| 1 | Build your lab with [Vagrant](../vagrant/README.md) or [by hand](../mock-exam/setup.md), then [lab 01](../exam_objectives/01-essential-tools/tasks.md) ([▶ video](https://www.youtube.com/watch?v=Nf5Q1kMw6cM&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)) | Find files, search text and make an archive |
| 2 | [Lab 02](../exam_objectives/02-shell-scripts/tasks.md) ([▶ video](https://www.youtube.com/watch?v=EzkUlseWso4&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)), then [lab 03](../exam_objectives/03-operate-running-systems/tasks.md) ([▶ video](https://www.youtube.com/watch?v=aeDBzawCJiI&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)) | Write a short script and reset the root password |
| 3 | [Lab 04](../exam_objectives/04-local-storage/tasks.md) ([▶ video](https://www.youtube.com/watch?v=5jbNvO2RR1U&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)) | Create LVM and swap that survive a reboot |
| 4 | [Lab 05](../exam_objectives/05-file-systems/tasks.md) ([▶ video](https://www.youtube.com/watch?v=SCwQ7XLsyVo&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)) | Resize a volume and mount a home directory with autofs |
| 5 | [Lab 06](../exam_objectives/06-deploy-maintain/tasks.md) ([▶ video](https://www.youtube.com/watch?v=Lb70UqXPmJs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)), then [lab 07](../exam_objectives/07-networking/tasks.md) ([▶ video](https://www.youtube.com/watch?v=49mL0AZnpxM&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)) | Set up a repo, a cron job, an IP and a firewall rule |
| 6 | [Lab 08](../exam_objectives/08-users-groups/tasks.md) ([▶ video](https://www.youtube.com/watch?v=VzyppUlTXFs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)), then [lab 09](../exam_objectives/09-security/tasks.md) ([▶ video](https://www.youtube.com/watch?v=Ks82UfTHEw8&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)) | Fix a web server with SELinux still on |
| 7 | RHEL 9: [lab 10](../exam_objectives/10-containers/tasks.md) ([▶ video](https://www.youtube.com/watch?v=iY5pFQPzZQg&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI))<br>RHEL 10: [lab 11](../exam_objectives/11-flatpak/tasks.md) ([▶ video](https://www.youtube.com/watch?v=uQLkdbPYxcY&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)), and Task 5 (systemd timer) in [lab 06](../exam_objectives/06-deploy-maintain/tasks.md) | RHEL 9: run a container as a service<br>RHEL 10: install a Flatpak app and set up a timer |
| 8 | [Mock exams](../README.md#mock-exams) | Finish in 3 hours, and everything still works after a reboot |

- Try each task first, then watch the video.
- Only have 30 minutes? Do a few [quick questions](./quick-practice.md).
- Been away for a while? Redo the last step before you carry on.
- Finishing this doesn't guarantee a pass. Check yourself against the official objectives before you book: [RHEL 10](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam) or [RHEL 9.3](./exam-objectives-v9.3.md).

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
