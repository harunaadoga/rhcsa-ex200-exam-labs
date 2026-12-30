# RHCSA EX200 Mock Exam - Solutions

Try the [exam](./exam.md) first. Run everything as root unless stated otherwise.

[![Watch](https://img.shields.io/badge/Watch-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=dCsnTt0gIVs) [Watch me solve the full exam on RHEL 10](https://www.youtube.com/watch?v=dCsnTt0gIVs)

---

## node1

### 1. Networking
node1 starts on the wrong network (10.0.0.10), so use the console. Once this is done, SSH works again.

If you built the lab with the [Vagrant RHCSA lab](../vagrant/README.md), the connection is called `lab`. Leave Vagrant's `Wired connection 1` alone. On your own setup, use the name `nmcli con show` gives you.
```bash
nmcli con show        # find your connection name, e.g. ens18, enp1s0 or lab

# Replace enp1s0 with your connection name in both commands
nmcli con mod "enp1s0" ipv4.method manual \
  ipv4.addresses 192.168.70.10/24 \
  ipv4.gateway 192.168.70.1 \
  ipv4.dns 192.168.70.5 \
  ipv4.dns-search rhcsa.home \
  connection.autoconnect yes
nmcli con up "enp1s0"

# Verify
ip addr show
ip route
cat /etc/resolv.conf
```

You can also use `nmtui` instead. It is available in the exam, and either tool is fine:
1. Run `nmtui` and choose **Edit a connection**, then your connection.
2. Set **IPv4 CONFIGURATION** to **Manual**, then **Show**. Replace the address with `192.168.70.10/24`, set the gateway to `192.168.70.1`, the DNS server to `192.168.70.5` and the search domain to `rhcsa.home`.
3. Make sure **Automatically connect** is ticked, then choose **OK** and **Back**.
4. Choose **Activate a connection**, then **Deactivate** and **Activate** your connection to apply the change.

Don't skip step 4. Saving in nmtui doesn't apply anything, and restarting NetworkManager isn't enough either: the old address stays next to the new one. Run `nmcli con up` with your connection name to fix it.

Then run the same verify commands.

### 2. Hostname
```bash
hostnamectl set-hostname servera.rhcsa.home

# Verify
hostname
```

### 3. Repositories
```bash
vi /etc/yum.repos.d/rhcsa.repo
```
Add these lines, then save and quit:
```ini
[BaseOS]
name=BaseOS
baseurl=http://repo.rhcsa.home/repo/BaseOS/
enabled=1
gpgcheck=0

[AppStream]
name=AppStream
baseurl=http://repo.rhcsa.home/repo/AppStream/
enabled=1
gpgcheck=0
```
```bash
dnf clean all

# Verify
dnf repolist
```

### 4. Users and groups
```bash
groupadd teamgrp
useradd -G teamgrp james
useradd -G teamgrp olivia
useradd -s /sbin/nologin emma

echo "james:flamingo" | chpasswd
echo "olivia:flamingo" | chpasswd
echo "emma:flamingo" | chpasswd

# Verify
id james
id olivia
id emma
grep emma /etc/passwd                   # /sbin/nologin
```

### 5. User with UID
```bash
useradd -u 3456 lucas
echo "lucas:flamingo" | chpasswd

# Verify
id lucas
```

### 6. Password aging
For users created from now on:
```bash
vi /etc/login.defs
```
Change the `PASS_MAX_DAYS` line to this, then save and quit:
```
PASS_MAX_DAYS   25
```
Verify:
```bash
grep ^PASS_MAX_DAYS /etc/login.defs     # PASS_MAX_DAYS   25
```
> The task asks for users created from now on, so existing users don't need changing.
>
> In the real exam the task may only say "set the password age to 25 days", without saying new or existing users. Then do both: set `PASS_MAX_DAYS` in `/etc/login.defs`, and run `chage -M` on the users that already exist.

### 7. Find files
Create the directory first. Copying into a directory that doesn't exist fails, or creates a single file instead. If `find` prints messages about `/proc`, ignore them. The copy still works.
```bash
mkdir /root/daniel-files
find / -type f -user daniel -exec cp {} /root/daniel-files/ \;

# Verify
ls -l /root/daniel-files
```

### 8. Collaborative directory
```bash
mkdir /home/teamwork
chgrp teamgrp /home/teamwork
chmod 2770 /home/teamwork

# Verify
ls -ld /home/teamwork                   # drwxrws---. root teamgrp
su - james -c "touch /home/teamwork/test"
ls -l /home/teamwork/test               # group is teamgrp
```

### 9. Web server
Three problems: the SELinux port, the file's permissions, and the file's SELinux context. Find them one at a time: try it, read the error, fix it.

**1. Try to start httpd**
```bash
systemctl start httpd                   # fails
journalctl -u httpd --no-pager -n 20    # Permission denied ... make_sock ... :84
```
SELinux only lets httpd use the ports in `http_port_t`, and 84 isn't one of them.

**2. Allow port 84 in SELinux, then start httpd**
```bash
dnf install -y policycoreutils-python-utils
semanage port -l | grep http_port_t     # 84 is not in the list
semanage port -a -t http_port_t -p tcp 84

systemctl enable --now httpd
systemctl status httpd                  # active (running)
```

**3. Try the page**
```bash
curl http://localhost:84/page1.html     # 403 Forbidden
ls -lZ /var/www/html/page1.html         # -rw------- ... admin_home_t
```
Two problems: only root can read the file, and its SELinux label is wrong because it was moved from /root.
```bash
chmod 644 /var/www/html/page1.html
restorecon -v /var/www/html/page1.html

curl http://localhost:84/page1.html     # mock exam passed
```

**4. Open the firewall for other hosts**
```bash
firewall-cmd --permanent --add-port=84/tcp
firewall-cmd --reload
```
Verify from node2:
```bash
curl http://servera.rhcsa.home:84/page1.html   # mock exam passed
```

### 10. Search text
```bash
grep ocean /usr/share/dict/words > /root/ocean.txt

# Verify
cat /root/ocean.txt
```

### 11. Archive
```bash
mkdir -p /backup
tar -czf /backup/doc_backup.tar.gz /usr/share/doc

# Verify
file /backup/doc_backup.tar.gz
```

### 12. Cron job
```bash
crontab -e -u olivia
```
Add this line, then save and quit:
```
*/4 * * * * logger "Mock exam in progress"
```
Verify:
```bash
crontab -l -u olivia
# after 4 minutes:
journalctl | grep "Mock exam in progress"
```

### 13. NTP
```bash
dnf install -y chrony
vi /etc/chrony.conf
```
Put `#` in front of the `pool` line, add this line, then save and quit:
```
server repo.rhcsa.home iburst
```
```bash
systemctl enable chronyd
systemctl restart chronyd

# Verify
chronyc sources                         # repo.rhcsa.home, ^* when synced
```

### 14. Autofs home directory
```bash
useradd -u 3001 -M -b /remotehome netuser1
echo "netuser1:flamingo" | chpasswd

dnf install -y autofs nfs-utils
vi /etc/auto.master.d/remotehome.autofs
```
Add this line, then save and quit:
```
/remotehome  /etc/auto.remotehome
```
```bash
vi /etc/auto.remotehome
```
Add this line, then save and quit:
```
netuser1  -rw,sync  repo.rhcsa.home:/home/netuser1
```
```bash
systemctl enable --now autofs

# Verify
su - netuser1
```
Wait for netuser1's prompt, then:
```bash
pwd                                     # /remotehome/netuser1
touch testfile
exit
```

> As root, `ls /remotehome/netuser1` says Permission denied. That's normal: the NFS server treats root from other machines as an unknown user. Test as `netuser1`, as above.

---

## node2

### 15. Root password
Use the VM console, not SSH. You need to see the screen from the moment it boots.

On the [Vagrant RHCSA lab](../vagrant/README.md), `vagrant ssh node2` followed by `sudo -i` would still get you a root shell, without knowing the root password. Don't use it here: it skips the whole point of the task. Open node2's console in VirtualBox instead.

**Open the GRUB editor (version 9 and 10)**
1. Restart the VM. You can't log in yet, so restart it from your hypervisor: in VirtualBox, **Machine > Reset**; in Proxmox, **Reboot** (or **Reset** if it doesn't respond); elsewhere, use the VM's Reset or Restart button. Pressing Ctrl+Alt+Del at the login prompt also works (in VirtualBox: **Input > Keyboard > Insert Ctrl+Alt+Delete**).
2. When the boot menu appears, press the Down arrow to stop the countdown, then Up to go back to the top entry. The top entry is your normal kernel. Don't use the rescue entry.
3. Press `e`. Move down to the line that starts with `linux` and press `Ctrl+e` to jump to the end of it.

**Version 9 (RHEL, Rocky Linux or AlmaLinux): `rd.break`**

4. Type a space and `rd.break`, then press `Ctrl+x`.
5. At the `switch_root:/#` prompt:
```bash
mount -o remount,rw /sysroot
chroot /sysroot
passwd root                             # flamingo
touch /.autorelabel
exit
exit
```

**Version 10 (RHEL, Rocky Linux or AlmaLinux): `init=/bin/bash`**

On version 10, `rd.break` asks for the root password, so use this instead. It works on version 9 too.

4. Type a space and `init=/bin/bash`, then press `Ctrl+x`.
5. At the `bash-5.2#` prompt:
```bash
mount -o remount,rw /
passwd root                             # flamingo
touch /.autorelabel
exec /sbin/init
```

Nothing shows on screen while you type the password. That's normal. The SELinux relabel runs and the VM reboots by itself. Then log in as root with `flamingo`.

### 16. Resize a logical volume
```bash
lvs                                     # datalv is 200M
df -hT /data                            # ext4
lvresize -r -L 300M /dev/datavg/datalv

# Verify
lvs
df -h /data
```
> XFS can grow but not shrink. If the task asks you to make an XFS volume smaller, it can't be done in place.

### 17. Repositories
On node2:
```bash
vi /etc/yum.repos.d/rhcsa.repo
```
Add these lines, then save and quit:
```ini
[BaseOS]
name=BaseOS
baseurl=http://repo.rhcsa.home/repo/BaseOS/
enabled=1
gpgcheck=0

[AppStream]
name=AppStream
baseurl=http://repo.rhcsa.home/repo/AppStream/
enabled=1
gpgcheck=0
```
```bash
dnf clean all

# Verify
dnf repolist                            # BaseOS and AppStream
```

### 18. New logical volume
**Find your empty 2GB disk first.** Disk names like `sdb` can change between boots, so don't assume:
```bash
lsblk -d -o NAME,SIZE
```
Setting `DISK` is optional. It lets you paste the commands below as they are. If you know your disk name, type it instead: `/dev/sdb` for `$DISK`, and `/dev/sdb1` for `${DISK}1`.
```bash
DISK=/dev/sdb                           # your empty 2GB disk, e.g. /dev/sda, /dev/sdb or /dev/vdb
```

16MB x 40 = 640MB, so the LVM partition needs more than 640MB.
> Not sure of the maths? Bash can do it: `echo $((16*40))` prints `640`.

`parted` takes a start and an end, not a size. `1MiB 801MiB` makes an 800MiB partition:
- It starts at 1MiB, not 0, to leave room for the partition table.
- 800MiB is 640MB plus some spare, because LVM uses a little space for itself. At exactly 640MB, only 39 extents fit.

> Prefer `fdisk`? It works just as well. Watch [Part 4 of the playlist](https://www.youtube.com/watch?v=5jbNvO2RR1U&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI), where I use it for LVM and swap. The sizes to use here are `+800M` for LVM and `+512M` for swap.

```bash
parted $DISK mklabel gpt
parted $DISK mkpart lvm 1MiB 801MiB
parted $DISK set 1 lvm on
udevadm settle

pvcreate ${DISK}1
vgcreate -s 16M finance ${DISK}1
lvcreate -l 40 -n payroll finance
mkfs.ext3 /dev/finance/payroll
mkdir -p /mnt/payroll
vi /etc/fstab
```
Add this line at the end, then save and quit. A logical volume's path never changes, so it's safe in fstab:
```
/dev/finance/payroll  /mnt/payroll  ext3  defaults  0 0
```
```bash
systemctl daemon-reload
mount -a

# Verify
vgdisplay finance | grep "PE Size"      # 16.00 MiB
lvs                                     # 640.00m
df -hT /mnt/payroll                     # ext3
```

### 19. Swap
Same disk as Task 18. If you set `DISK`, set it again in a new shell.

The swap starts where the LVM partition ends: 801MiB + 512MiB = 1313MiB.
```bash
parted $DISK mkpart swap linux-swap 801MiB 1313MiB
udevadm settle
mkswap ${DISK}2
blkid -s UUID -o value ${DISK}2         # copy this UUID
vi /etc/fstab
```
Add this line at the end with your UUID, then save and quit:
```
UUID=<your-uuid>  swap  swap  defaults  0 0
```
> Use the UUID, not `/dev/sdb2`. If the disk names change at the next boot, a device name in fstab points at the wrong partition, or at nothing. The UUID always finds the right one.

```bash
systemctl daemon-reload
swapon -a

# Verify
swapon --show                           # your new 512M swap, plus any existing swap
```
> On the Vagrant RHCSA lab, node2 has no swap to begin with, so only the new one shows.

### 20. Tuning profile
```bash
dnf install -y tuned
systemctl enable --now tuned
tuned-adm recommend                     # virtual-guest on most VMs
```
Set the profile it shows. For example, if it shows `virtual-guest`:
```bash
tuned-adm profile virtual-guest

# Verify
tuned-adm active                        # Current active profile: virtual-guest
```

### 21a. RHEL 9: Rootless container as a service

As root:
```bash
dnf install -y podman
mkdir -p /srv/uploads /srv/reports
chown devops:devops /srv/uploads /srv/reports
loginctl enable-linger devops
```

Log in as devops with SSH, not `su`, or `systemctl --user` fails. The password is `flamingo`:
```bash
ssh devops@node2
```
Then, as devops:
```bash
podman login -u rhcsa -p Passw0rd repo.rhcsa.home:5000
podman run -d --name filebox \
  -v /srv/uploads:/opt/outbox:Z \
  -v /srv/reports:/opt/inbox:Z \
  repo.rhcsa.home:5000/rhcsa/filebox:latest

mkdir -p ~/.config/systemd/user
cd ~/.config/systemd/user
podman generate systemd --name filebox --files --new
podman stop filebox
podman rm filebox

systemctl --user daemon-reload
systemctl --user enable --now container-filebox.service
```
> `podman generate systemd` prints a deprecation warning. Ignore it, the unit file is still created.

Verify:
```bash
systemctl --user status container-filebox.service
touch /srv/uploads/from-host
podman exec filebox ls /opt/outbox             # from-host
podman exec filebox touch /opt/inbox/from-container
ls -l /srv/reports                             # from-container
```

### 21b. RHEL 10: Flatpak

As root. Flatpak commands run as root work system-wide.
```bash
dnf install -y flatpak
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub org.mozilla.firefox
```
> The install also downloads the runtime Firefox needs, about 500MB, so it can take a few minutes.

Verify:
```bash
flatpak remotes                                # flathub  system
flatpak list --app                             # Firefox
```

### 21c. RHEL 10: Systemd timer

As root. First, the service:
```bash
vi /etc/systemd/system/exam-report.service
```
Add these lines, then save and quit:
```ini
[Unit]
Description=Exam report

[Service]
Type=oneshot
ExecStart=/usr/bin/logger "Exam report done"
```
Then the timer:
```bash
vi /etc/systemd/system/exam-report.timer
```
Add these lines, then save and quit:
```ini
[Unit]
Description=Run exam-report every day at 04:30

[Timer]
OnCalendar=*-*-* 04:30:00
Persistent=true

[Install]
WantedBy=timers.target
```
- The timer and the service have the same name, so the timer starts `exam-report.service` without being told.
- `Persistent=true` runs a missed run at the next boot.

Enable the **timer**, not the service:
```bash
systemctl daemon-reload
systemctl enable --now exam-report.timer

# Verify
systemctl list-timers exam-report.timer        # NEXT is 04:30
systemctl start exam-report.service            # run it once by hand
journalctl -n 20 | grep "Exam report done"
```
> Can't remember the format? Run `man systemd.timer` and search for `Persistent`. For the time format, run `man systemd.time`. You can use both in the exam.

---

## When you finish

1. **Reboot both nodes** from inside each one with `reboot`. Red Hat requires every change to survive a reboot, so anything that doesn't is marked wrong.
2. **Grade yourself.** Log in as root on each node and run its grader. The prep scripts saved them in `/root`:
   ```bash
   bash /root/grade-node1.sh        # on node1
   bash /root/grade-node2.sh        # on node2
   ```
   Each one prints PASS or FAIL for every check, then your score. The node2 grader marks 21a (RHEL 9), or 21b and 21c (RHEL 10), to match the version of your VMs. To mark the other version, run `EXAM=9 bash /root/grade-node2.sh` or `EXAM=10 bash /root/grade-node2.sh`.
3. **Fix what failed.** For each FAIL, go back to that task above, compare it with what you did, fix it, and run the grader again. Check names and paths first: `doc_back.tar.gz` instead of `doc_backup.tar.gz` is a FAIL, even if the archive is fine.
4. **Try again from scratch** whenever you like: restore your clean snapshot and run the prep scripts again ([setup guide](./setup.md), step 6, or the [Vagrant RHCSA lab](../vagrant/README.md)).
5. **Next:** try [Mock Exam 2](../mock-exam-2/exam.md).
6. **Passed everything?** Watch [what to do after the RHCSA](https://www.youtube.com/watch?v=eETayd2N5Pg).

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
