# RHCSA EX200 Mock Exam 2

> Still being tested. Found a problem? [Open an issue](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/issues).

**Time:** 3 hours. **Tasks:** 22.

Do [Mock Exam 1](../mock-exam/exam.md) first. This one covers the objectives it doesn't: scripts, sudo, SSH keys, NFS mounts, journals, boot targets, XFS and VFAT.

Task 22 depends on your exam version: **22a** for the RHEL 9 exam, **22b** and **22c** for the RHEL 10 exam. Do only the ones for your version.

## Prepare

It uses the same VMs as Mock Exam 1: see [setup](../mock-exam/setup.md). Revert node1 and node2 to your `clean` snapshot, then run as root:

```bash
# on node2
curl -O https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-2/prep-node2.sh
bash prep-node2.sh

# on node1
curl -O https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-2/prep-node1.sh
bash prep-node1.sh
```

Then start your timer.

## Rules

- No internet, no notes. `man` pages and `/usr/share/doc` are allowed.
- This lab uses the internet in one task only: for the container image in 22a, or Flathub in 22b.
- All changes must survive a reboot. Reboot both nodes at the end.
- Use the VM console. SSH is optional unless a task asks for it.

## Environment

| Item | Value |
|------|-------|
| node1 root password | the one you set during install |
| node2 root password | unknown, see Task 16 |
| `hadoga` password | the one you set during setup |
| Repo server | repo.rhcsa.home |
| BaseOS | http://repo.rhcsa.home/repo/BaseOS/ |
| AppStream | http://repo.rhcsa.home/repo/AppStream/ |
| Containerfile (22a) | http://repo.rhcsa.home/containers/Containerfile |
| Flatpak remote (22b) | https://dl.flathub.org/repo/flathub.flatpakrepo |
| Default password for new users | `flamingo` |

---

## node1

**1. Networking and hostname**
node1 is not on the lab network. Use its console. Configure node1 with:
- IPv4 address: 192.168.70.10/24
- Gateway: 192.168.70.1 (or your lab network's gateway)
- DNS: 192.168.70.5
- DNS search domain: rhcsa.home
- Hostname: `alpha.rhcsa.home`

**2. Software**
- Configure BaseOS and AppStream from the URLs above as the default repositories
- Install the package `zip`
- Remove the package `tree`

**3. Users and groups**
- Create a group named `developers` with GID `5000`
- Create users `maya` and `noah` as members of `developers`. `developers` is not their primary group.
- Create user `sofia` with UID `4100`, not a member of `developers`. Her account expires on 31 December 2030.
- All three users have the password `flamingo`

**4. Password aging**
maya's password must expire after 60 days. She gets a warning 10 days before.

**5. Sudo**
Members of `developers` can run any command with `sudo`, without a password.

**6. Default permissions**
When `noah` logs in and creates something new:
- Files get the permissions `rw-r-----`
- Directories get the permissions `rwxr-x---`

**7. Find files**
Find all files larger than 5MB in `/opt/projects` and save their full paths to `/root/bigfiles.txt`.

**8. Search text**
Find all lines in `/usr/share/dict/words` that start with `under` and end with `ing`. Save them, in the original order, to `/root/under.txt`.

**9. Archive**
Create a bzip2-compressed tar archive of `/etc` named `/root/etc_backup.tar.bz2`.

**10. Shell script**
Create the script `/root/usercheck.sh`. It takes one username:
- If the user exists, it prints `<username> has UID <uid>`, for example `maya has UID 1002`
- If the user doesn't exist, it prints `<username> not found`
- With no username, it prints `Usage: ./usercheck.sh username`

**11. Cron job**
As user `noah`, run `logger "Daily check"` at 18:30, Monday to Friday.

**12. System journal**
Logs on node1 must be kept after a reboot.

**13. Web server**
httpd on node1 is configured to serve the website in `/var/www/site`, but it isn't working. Fix it so that:
- It starts at boot
- `curl http://alpha.rhcsa.home` shows `exam two works`, from node1 and from other hosts

SELinux must stay enforcing. Don't move the website.

**14. SSH keys and copying files**
- As user `maya` on node1, set up key-based SSH login to `hadoga` on node2, without a password
- As `maya`, copy `/etc/hosts` from node1 to `/home/hadoga/hosts.node1` on node2, over SSH

**15. NFS**
Mount `repo.rhcsa.home:/home/netuser1` on `/mnt/projects`. It must be read-only and mount at boot.

---

## node2

node2 has no repositories. Set up BaseOS and AppStream as soon as you can log in, because later tasks need packages.

**16. Root password**
Reset the root password of node2 to `flamingo`.

**17. Boot target**
node2 boots into the graphical target. Make it boot into the multi-user target.

**18. Logical volume with XFS**
Using the empty 2GB disk (find its name with `lsblk`):
- Create volume group `research` with a physical extent size of 8MB
- Create logical volume `results` with 60 extents
- Format it as `xfs` and mount it persistently at `/mnt/results`, using its UUID

**19. Swap on a logical volume**
In the volume group `research`, create a 256MB logical volume named `swaplv`. Use it as swap, persistently. Don't touch any existing swap.

**20. VFAT partition**
On the same 2GB disk, create a 300MB partition:
- Format it as `vfat` with the label `USBDATA`
- Mount it persistently at `/mnt/usbdata`, using its label

**21. Extend a logical volume**
Extend the logical volume `/dev/datavg/datalv` and its filesystem to 600MB, without losing the data in `/data`. A size between 580MB and 620MB is acceptable.

**22. Tasks for your exam version**
RHEL 9: do 22a. RHEL 10: do 22b and 22c.

**22a. RHEL 9: Containers**
As user `haruna` (already exists, password `flamingo`):
- Build an image named `web_image` using the Containerfile from `http://repo.rhcsa.home/containers/Containerfile`
- Run a container named `haruna_web` from that image
- Map port 8000 on node2 to port 80 in the container
- Map host directory `/opt/user_files` to `/opt/userfiles` in the container
- Run it as a systemd user service named `container-haruna_web` that starts at boot, without `haruna` logging in

**22b. RHEL 10: Flatpak for one user**
- Install Flatpak
- For `hadoga` only, add a remote named `flathub` from the URL above
- For `hadoga` only, install Firefox (`org.mozilla.firefox`)

Neither may be available system-wide.

**22c. RHEL 10: Systemd timer**
As root:
- Create a service named `health-check.service` that runs `logger "Health check done"`
- Create a timer named `health-check.timer` that runs the service at minute 0, 15, 30 and 45 of every hour
- The timer must start at boot

---

**Finished?** Reboot both nodes, then grade yourself as root: run `bash /root/grade-node1.sh` on node1 and `bash /root/grade-node2.sh` on node2. Then compare with the [solutions](./solutions.md).

These are original practice tasks based on the public exam objectives. They are not real exam questions.
