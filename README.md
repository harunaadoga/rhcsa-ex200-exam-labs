# RHCSA EX200 Exam Labs

Free hands-on labs for the RHCSA (EX200), with a video for every lab and full mock exams that mark your work.

Works on RHEL, Rocky Linux and AlmaLinux, versions 9 and 10.

[![YouTube Playlist](https://img.shields.io/badge/YouTube-RHCSA%20Playlist-red?logo=youtube)](https://www.youtube.com/playlist?list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)
![License](https://img.shields.io/badge/license-GPL--3.0-blue)

## Start Here

| You want to | Go to |
|---|---|
| Learn the basics first | [New to Linux?](./docs/new-to-linux.md) The first commands, `vi` and 15 small tasks, with a [video](https://www.youtube.com/watch?v=0BvZ1FKAYoA) |
| Know where to start | [Recommended study order](./docs/study-order.md): what to do first, and when to move on |
| Try it now | [40 quick questions](./docs/quick-practice.md) on one VM, with answers |
| Build the lab | [One command with Vagrant](./vagrant/README.md) or [set it up yourself](./mock-exam/setup.md) |
| Learn each topic | [11 labs with videos](#exam-objectives) |
| Test yourself | [Mock exams](#mock-exams), then [watch me solve the first one](https://www.youtube.com/watch?v=dCsnTt0gIVs) |
| Get ready for exam day | [Exam day tips, and 10 mistakes to avoid](./docs/exam-day.md) |
| Try again after a fail | [Start here](https://www.youtube.com/watch?v=0ZYJFrA90FU) |
| Ask a question | [Discussions](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/discussions) |

**More:** [YouTube playlist](https://www.youtube.com/playlist?list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) | [RHEL 10 objectives](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam) | [RHEL 9.3 objectives](./docs/exam-objectives-v9.3.md) | [Quick reference](./docs/quick-reference.md) | [Resources](./docs/resources.md)

## Build the Whole Lab in One Command

On an Intel or AMD computer with [VirtualBox](https://www.virtualbox.org/wiki/Downloads) and [Vagrant](https://developer.hashicorp.com/vagrant/install), one command builds all three VMs (repo, node1 and node2), ready for the labs and the mock exam. It uses AlmaLinux 10, a free rebuild of RHEL 10, because there's no public RHEL 10 Vagrant box:

```bash
git clone https://github.com/harunaadoga/rhcsa-ex200-exam-labs
cd rhcsa-ex200-exam-labs/vagrant
ISO=~/Downloads/AlmaLinux-10.3-x86_64-dvd.iso vagrant up
```

You need the AlmaLinux 10 DVD ISO. Full steps, checks and snapshots: [Vagrant RHCSA lab](./vagrant/README.md). On a Mac with Apple Silicon, or for RHEL or Rocky Linux, use the [setup guide](./mock-exam/setup.md).

## RHEL 9 or RHEL 10 Exam: What's Different

When you book the RHCSA, you choose the exam version. The RHEL 9 exam (version 9.3 at the time of writing) and the RHEL 10 exam test mostly the same skills. These are the differences in the objectives:

| Objective | RHEL 9 exam | RHEL 10 exam |
|---|---|---|
| Containers with Podman | ✅ | ❌ Removed |
| Set-GID directories for collaboration | ✅ | ❌ Removed |
| Diagnose and address SELinux policy violations | ✅ | ❌ Removed |
| Partitions on MBR disks | ✅ | ❌ GPT only |
| Install and remove Flatpak packages, and configure Flatpak repositories | ❌ | ✅ New |
| Configure RPM repositories, and install and remove RPM packages | Part of "install and update software" | ✅ Its own section |
| Schedule tasks with systemd timers | ❌ at and cron only | ✅ New |

Everything else, from essential tools to SELinux, is on both.

▶ [Watch: RHCSA EX200 on RHEL 10, what changed](https://www.youtube.com/watch?v=A8p1bZWebOI&t=44s)

**Which labs to do:**

| Your exam | Labs | Mock exams |
|-----------|------|-----------|
| RHEL 9 | 01 to 10 | Containers task |
| RHEL 10 | 01 to 09, and 11 | Flatpak and timer tasks |

Practise on the same major version as your exam: RHEL, Rocky Linux or AlmaLinux 9 for the RHEL 9 exam, 10 for the RHEL 10 exam.

**The full objectives:**
- **RHEL 10:** the [EX200 exam page](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam), under "Study points for the exam". Red Hat only shows the newest version there.
- **RHEL 9.3:** [the full list](./docs/exam-objectives-v9.3.md), with every objective that changed in RHEL 10 marked. Red Hat no longer shows it online.

Red Hat can change the objectives at any time, so check the official page before you book.

## Which Linux to Use

The exam runs on RHEL, but Rocky Linux and AlmaLinux are rebuilds of RHEL, so the same commands work on all three.

| Distro | Cost | Notes |
|--------|------|-------|
| [RHEL](https://developers.redhat.com/register) | Free developer subscription | Exactly what the exam uses |
| [Rocky Linux](https://rockylinux.org/download) | Free | No account needed |
| [AlmaLinux](https://almalinux.org/get-almalinux/) | Free | No account needed |

Use the same major version as your exam: 9 for the RHEL 9 exam, 10 for the RHEL 10 exam.

**Tested on:** RHEL 10.2 on Proxmox VE 9.2, using the [setup guide](./mock-exam/setup.md). AlmaLinux 10.3 on VirtualBox 7.2.6 and Vagrant 2.4.9 (Ubuntu 26.04), using the [Vagrant RHCSA lab](./vagrant/README.md).

## How to Use

1. **New to Linux, or need to go over the basics?** Start with [New to Linux](./docs/new-to-linux.md), then come back here.
2. Build the lab: `node1` and `node2` running RHEL, Rocky Linux or AlmaLinux. A third `repo` VM is optional for the labs and needed for the mock exam. See the [setup guide](./mock-exam/setup.md). On VirtualBox, the [Vagrant RHCSA lab](./vagrant/README.md) builds all three with one command.
3. Work through each objective in order
4. Try every task **before** opening the solution
5. Watch the matching video if you get stuck
6. Finish with the mock exams

---

## Exam Objectives

| # | Objective | Tasks | Solutions | Video |
|---|-----------|-------|-----------|-------|
| 01 | Understand and Use Essential Tools | [Tasks](./exam_objectives/01-essential-tools/tasks.md) | [Solutions](./solutions/01-essential-tools/tasks.md) | [![Part 1](https://img.shields.io/badge/Part%201-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=Nf5Q1kMw6cM&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 02 | Create Simple Shell Scripts | [Tasks](./exam_objectives/02-shell-scripts/tasks.md) | [Solutions](./solutions/02-shell-scripts/tasks.md) | [![Part 2](https://img.shields.io/badge/Part%202-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=EzkUlseWso4&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 03 | Operate Running Systems | [Tasks](./exam_objectives/03-operate-running-systems/tasks.md) | [Solutions](./solutions/03-operate-running-systems/tasks.md) | [![Part 3](https://img.shields.io/badge/Part%203-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=aeDBzawCJiI&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 04 | Configure Local Storage | [Tasks](./exam_objectives/04-local-storage/tasks.md) | [Solutions](./solutions/04-local-storage/tasks.md) | [![Part 4](https://img.shields.io/badge/Part%204-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=5jbNvO2RR1U&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 05 | Create and Configure File Systems | [Tasks](./exam_objectives/05-file-systems/tasks.md) | [Solutions](./solutions/05-file-systems/tasks.md) | [![Part 5](https://img.shields.io/badge/Part%205-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=SCwQ7XLsyVo&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 06 | Deploy, Configure, and Maintain Systems | [Tasks](./exam_objectives/06-deploy-maintain/tasks.md) | [Solutions](./solutions/06-deploy-maintain/tasks.md) | [![Part 6](https://img.shields.io/badge/Part%206-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=Lb70UqXPmJs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 07 | Manage Basic Networking | [Tasks](./exam_objectives/07-networking/tasks.md) | [Solutions](./solutions/07-networking/tasks.md) | [![Part 7](https://img.shields.io/badge/Part%207-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=49mL0AZnpxM&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 08 | Manage Users and Groups | [Tasks](./exam_objectives/08-users-groups/tasks.md) | [Solutions](./solutions/08-users-groups/tasks.md) | [![Part 8](https://img.shields.io/badge/Part%208-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=VzyppUlTXFs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 09 | Manage Security | [Tasks](./exam_objectives/09-security/tasks.md) | [Solutions](./solutions/09-security/tasks.md) | [![Part 9](https://img.shields.io/badge/Part%209-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=Ks82UfTHEw8&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 10 | Manage Containers (RHEL 9) | [Tasks](./exam_objectives/10-containers/tasks.md) | [Solutions](./solutions/10-containers/tasks.md) | [![Part 10](https://img.shields.io/badge/Part%2010-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=iY5pFQPzZQg&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |
| 11 | Manage Software: Flatpak (RHEL 10) | [Tasks](./exam_objectives/11-flatpak/tasks.md) | [Solutions](./solutions/11-flatpak/tasks.md) | [![Part 11](https://img.shields.io/badge/Part%2011-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=uQLkdbPYxcY&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) |

---

## Mock Exams

Each one is 3 hours across 2 servers, and marks your work at the end. Take them after you finish the labs, in this order:

| # | What it's like | Exam | Solutions | Video |
|---|---|---|---|---|
| 1 | 21 tasks. Start here | [Exam](./mock-exam/exam.md) | [Solutions](./mock-exam/solutions.md) | [![Watch](https://img.shields.io/badge/Watch-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=dCsnTt0gIVs) |
| 2 | 22 tasks, and different skills: scripts, sudo, SSH keys, NFS, swap on LVM | [Exam](./mock-exam-2/exam.md) | [Solutions](./mock-exam-2/solutions.md) | Coming soon |
| 3 | 22 tasks. The hardest: find what's broken and fix it. **Still being tested** | [Exam](./mock-exam-3/exam.md) | [Solutions](./mock-exam-3/solutions.md) | Coming soon |

All three use the same 3 VMs: see the [setup guide](./mock-exam/setup.md). The last task has a RHEL 9 version (containers) and a RHEL 10 version (Flatpak and a systemd timer).

> If a script or task doesn't work on your setup, please [open an issue](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/issues).

---
## Staying Up to Date

The labs get fixes and updates. If you forked this repo, click **Sync fork** on your fork's page to get the latest changes. If you cloned it, run `git pull`.

To get notified of new versions, click **Watch** > **Custom** > **Releases** at the top of this page.

---

## Disclaimer

This is an independent, community project. It is not affiliated with, endorsed by, or sponsored by Red Hat, Inc.

The tasks are practice material based on the publicly available [EX200 exam objectives](https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam). This repository does not contain real exam questions or any content covered by the Red Hat exam NDA.

Red Hat, Red Hat Enterprise Linux, RHEL and RHCSA are trademarks of Red Hat, Inc. in the U.S. and other countries.

## Contributing

Found a mistake or have a better solution? See [CONTRIBUTING.md](./CONTRIBUTING.md).

## Support

If these labs helped you prepare or pass, **give the repo a ⭐** and share it with someone studying for the RHCSA. It helps others find it.

## License

Copyright (C) 2025-2027 Haruna Adoga. Licensed under [GPL-3.0](./LICENSE).

If you copy or adapt any part of this repo, you must keep this credit, with the link (additional term under section 7(b) of the GPL):

> Based on [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
