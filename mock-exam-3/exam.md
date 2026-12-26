# RHCSA EX200 Mock Exam 3

> Still being tested. Found a problem? [Open an issue](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/issues).

**Time:** 3 hours. **Tasks:** 22.

The hardest of the three. Several things on these servers are already broken, and you have to find out why. Do [Mock Exam 1](../mock-exam/exam.md) and [Mock Exam 2](../mock-exam-2/exam.md) first.

Task 22 depends on your exam version: **22a** for the RHEL 9 exam, **22b** and **22c** for the RHEL 10 exam. Do only the ones for your version.

## Prepare

It uses the same VMs as Mock Exam 1: see [setup](../mock-exam/setup.md). Revert node1 and node2 to your `clean` snapshot, then run as root:

```bash
# on node2
curl -O https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-3/prep-node2.sh
bash prep-node2.sh

# on node1
curl -O https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-3/prep-node1.sh
bash prep-node1.sh
```

**node2 reboots by itself and won't come back up properly. That's part of the exam.** Then start your timer.

## Rules

- No internet, no notes. `man` pages and `/usr/share/doc` are allowed.
- This lab uses the internet in one task only: for the container image in 22a, or Flathub in 22b.
- All changes must survive a reboot. Reboot both nodes at the end.
- Use the VM console. SSH is optional unless a task asks for it.

## Environment

| Item | Value |
|------|-------|
| node1 root password | the one you set during install |
| node2 root password | treat it as unknown, see Task 18 |
| Repo server | repo.rhcsa.home |
| BaseOS | http://repo.rhcsa.home/repo/BaseOS/ |
| AppStream | http://repo.rhcsa.home/repo/AppStream/ |
| Containerfile (22a) | http://repo.rhcsa.home/containers/Containerfile |
| Flatpak remote (22b) | https://dl.flathub.org/repo/flathub.flatpakrepo |
| Default password for new users | `flamingo` |

---

## node1

**1. Networking**
node1 loses its network at every reboot. Use its console. Fix it, so that it comes up by itself with:
- IP address: 192.168.70.10/24
- Gateway: 192.168.70.1 (or your lab network's gateway)
- DNS: 192.168.70.5
- DNS search domain: rhcsa.home

**2. Name resolution**
node1 must reach node2 (192.168.70.20) by the name `db.rhcsa.home`. There is no DNS server for this name.

**3. Repositories**
The repositories in `/etc/yum.repos.d/exam.repo` don't work. Fix them, so that BaseOS and AppStream are both enabled and use the URLs above.

**4. SELinux**
SELinux on node1 must be enforcing, now and after a reboot.

**5. Password aging**
Passwords for all users created from now on must:
- Expire after 90 days
- Give a warning 14 days before

**6. Users and groups**
Do task 5 first, so it applies to these users.
- Create a group named `ops`
- Create user `ana`, with `ops` as an extra (supplementary) group
- Create user `ben`, with `ops` as his primary group
- Both have the password `flamingo`

**7. Fix a user**
User `carla` can't log in. Fix her account so that:
- She can log in and gets a Bash shell
- Her password is `flamingo`
- Her account never expires

**8. Limited sudo**
Members of `ops` can run `/usr/bin/systemctl restart crond` with `sudo`, and nothing else.

**9. File permissions**
Members of `ops` can't open `/srv/ops/plan.txt`. Fix it, so that:
- Members of `ops` can read and change the file
- Everyone else has no access
- `root` still owns the file

**10. Links**
For the file `/opt/report.txt`:
- Create a hard link `/opt/report-hard`
- Create a symbolic link `/opt/report-soft`

**11. Shell script**
Create the script `/root/countfiles.sh`. It takes one or more directories. For each one:
- If it's a directory, it prints `<directory>: <number> files`, counting all regular files in it and its subdirectories
- If it isn't, it prints `<directory>: not a directory`

With nothing given, it prints `Usage: ./countfiles.sh directory...`

**12. Runaway process**
Something on node1 keeps using the CPU, and it comes back when you kill it. Find it, stop it, and make sure it doesn't start at boot.

**13. SSH on a second port**
sshd must listen on port 2222 as well as port 22. Both must be reachable from other hosts. SELinux must stay enforcing.

**14. Firewall**
- Allow the `http` service
- Remove the `cockpit` service

**15. SELinux boolean**
Allow web server scripts to connect to a database over the network. Don't allow more than that.

**16. One-time job**
Use `at` to run `logger "Happy New Decade"` once, at 10:00 on 1 January 2030.

**17. Autofs home directory**
User `bobby` (UID `2060`, password `flamingo`) has a home directory exported from `repo.rhcsa.home:/home/bobby`.
- Create the user on node1 so the home directory is `/nethome/bobby`
- Configure autofs so it mounts automatically when `bobby` logs in

---

## node2

node2 has no repositories. Set up BaseOS and AppStream as soon as you can log in, because later tasks need packages.

**18. node2 doesn't boot**
- Reset the root password to `flamingo`
- Fix node2 so it boots normally
- `/archive` must mount the logical volume `/dev/datavg/archivelv` at boot. Don't lose its data.

**19. Extend a full volume group**
Extend `/dev/datavg/archivelv` and its filesystem to 1300MB. A size between 1280MB and 1320MB is acceptable.

`datavg` doesn't have enough free space. Use a 400MB partition on the empty 2GB disk to add more.

**20. Swap and a new volume group**
On the same 2GB disk:
- Create a 300MB swap partition and activate it persistently. Don't touch any existing swap.
- Create a 700MB partition for a volume group `media` with a physical extent size of 32MB
- In `media`, create a logical volume `videos` with 20 extents
- Format it as `ext4` with the label `VIDEOS`, and mount it persistently at `/mnt/videos` using its label

**21. Boot loader**
Set the boot menu timeout on node2 to 10 seconds.

**22. Tasks for your exam version**
RHEL 9: do 22a. RHEL 10: do 22b and 22c.

**22a. RHEL 9: Containers**
As user `haruna` (already exists, password `flamingo`):
- Build an image named `web_image` using the Containerfile from `http://repo.rhcsa.home/containers/Containerfile`
- Run a container named `haruna_web` from that image
- Map port 8000 on node2 to port 80 in the container
- Map host directory `/opt/user_files` to `/opt/userfiles` in the container
- Run it as a systemd user service named `container-haruna_web` that starts at boot, without `haruna` logging in

**22b. RHEL 10: Flatpak**
As root, system-wide:
- Install Flatpak
- Add a remote named `apps` from the URL above
- Install GNOME Calculator (`org.gnome.Calculator`) from `apps`

**22c. RHEL 10: Fix a systemd timer**
`cleanup.timer` should run `cleanup.service`, but nothing happens. Fix it, so that:
- `cleanup.service` runs `/usr/local/bin/cleanup.sh` without errors
- The timer runs it every Sunday at 03:00
- If node2 is off at that time, the missed run must happen when it next boots
- The timer starts at boot

---

**Finished?** Reboot both nodes, then grade yourself as root: run `bash /root/grade-node1.sh` on node1 and `bash /root/grade-node2.sh` on node2. Then compare with the [solutions](./solutions.md).

These are original practice tasks based on the public exam objectives. They are not real exam questions.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
