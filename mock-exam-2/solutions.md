# RHCSA EX200 Mock Exam 2 - Solutions

Try the [exam](./exam.md) first. Run everything as root unless stated otherwise.

---

## node1

### 1. Networking and hostname
node1 starts on the wrong network (10.0.0.10), so use the console.

On the [Vagrant RHCSA lab](../vagrant/README.md), the connection is called `lab`. Leave `Wired connection 1` alone.

```bash
nmcli con show                          # note the connection name
nmtui
```
1. Choose **Edit a connection**, then your connection.
2. **IPv4 CONFIGURATION:** Manual. Replace the address with `192.168.70.10/24`. Gateway `192.168.70.1`, DNS server `192.168.70.5`, search domain `rhcsa.home`.
3. Make sure **Automatically connect** is ticked, then **OK**, **Back** and **Quit**.

Saving in nmtui doesn't apply anything. Bring the connection up, with your connection name:
```bash
nmcli con up "enp1s0"
```

**Prefer `nmcli`, or nmtui isn't working?** These commands do the same job:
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
```

**Then set the hostname**, whichever way you did the networking:
```bash
hostnamectl set-hostname alpha.rhcsa.home

# Verify
ip addr show                            # 192.168.70.10/24, and no 10.0.0.10
ip route
cat /etc/resolv.conf
hostname                                # alpha.rhcsa.home
```

### 2. Software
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
dnf repolist
dnf install -y zip
dnf remove -y tree

# Verify
rpm -q zip tree                         # tree is not installed
```

### 3. Users and groups
```bash
groupadd -g 5000 developers
useradd -G developers maya
useradd -G developers noah
useradd -u 4100 -e 2030-12-31 sofia
passwd maya                             # flamingo
passwd noah                             # flamingo
passwd sofia                            # flamingo

# Verify
id maya
id noah
id sofia
chage -l sofia                          # Account expires: Dec 31, 2030
```
> `-G` adds an extra group. `-g` would change the primary group.

### 4. Password aging
```bash
chage -M 60 -W 10 maya

# Verify
chage -l maya
```

### 5. Sudo
```bash
visudo
```
Add this line at the end, then save and quit:
```
%developers ALL=(ALL) NOPASSWD: ALL
```
```bash
# Verify
su - maya
```
Wait for maya's prompt, then:
```bash
sudo whoami                             # root, no password asked
exit
```
> The `%` means it's a group.

### 6. Default permissions
New files start from 666 and directories from 777. The umask takes permissions away: 027 leaves 640 for files and 750 for directories.
```bash
vi /home/noah/.bashrc
```
Add this line at the end, then save and quit:
```
umask 027
```
```bash
# Verify
su - noah
```
Wait for noah's prompt, then:
```bash
touch testfile
mkdir testdir
ls -l                                   # rw-r----- and rwxr-x---
exit
```

### 7. Find files
```bash
find /opt/projects -type f -size +5M > /root/bigfiles.txt

# Verify
cat /root/bigfiles.txt                  # 3 files
```

### 8. Search text
```bash
grep '^under.*ing$' /usr/share/dict/words > /root/under.txt

# Verify
head /root/under.txt
```
> `^` is the start of the line, `$` is the end, and `.*` is anything in between.

### 9. Archive
```bash
dnf install -y bzip2
tar -cjf /root/etc_backup.tar.bz2 /etc

# Verify
file /root/etc_backup.tar.bz2           # bzip2 compressed data
```
> `z` is gzip, `j` is bzip2.

### 10. Shell script
```bash
vi /root/usercheck.sh
```
Add these lines, then save and quit:
```bash
#!/bin/bash
if [ "$1" = "" ]; then
    echo "Usage: ./usercheck.sh username"
elif id $1 &> /dev/null; then
    echo "$1 has UID $(id -u $1)"
else
    echo "$1 not found"
fi
```
```bash
chmod +x /root/usercheck.sh

# Verify
cd /root
./usercheck.sh maya
./usercheck.sh nobodyhere
./usercheck.sh
```
> `&> /dev/null` hides the output of `id`. The script only needs to know if it worked.

### 11. Cron job
```bash
crontab -e -u noah
```
Add this line, then save and quit:
```
30 18 * * 1-5 logger "Daily check"
```
```bash
# Verify
crontab -l -u noah
```
> Forgot the order of the fields? `cat /etc/crontab` shows it.

### 12. System journal
```bash
mkdir -p /var/log/journal
systemctl restart systemd-journald
journalctl --flush                      # start saving to disk now

# Verify
ls /var/log/journal                     # a folder with a long name
journalctl --list-boots                 # more than one boot, after your next reboot
```

### 13. Web server
```bash
systemctl enable --now httpd
curl http://alpha.rhcsa.home            # not our page
ls -Z /var/www/site                     # user_home_t, not httpd_sys_content_t
```
httpd runs, but SELinux doesn't let it read files with the wrong context. Put the default context back:
```bash
restorecon -Rv /var/www/site
```
Then open the firewall:
```bash
firewall-cmd --permanent --add-service=http
firewall-cmd --reload

# Verify
curl http://alpha.rhcsa.home            # exam two works
```
From node2, `curl http://alpha.rhcsa.home` works too.

### 14. SSH keys and copying files
As maya, not root:
```bash
su - maya
```
Wait for maya's prompt, then run these one at a time:
```bash
ssh-keygen                              # press Enter for all prompts
```
```bash
ssh-copy-id hadoga@node2                # enter hadoga's password once
```
```bash
scp /etc/hosts hadoga@node2:/home/hadoga/hosts.node1

# Verify
ssh hadoga@node2 ls -l hosts.node1      # no password asked
exit
```

### 15. NFS
```bash
dnf install -y nfs-utils
mkdir -p /mnt/projects
vi /etc/fstab
```
Add this line at the end, then save and quit:
```
repo.rhcsa.home:/home/netuser1  /mnt/projects  nfs  ro  0 0
```
```bash
systemctl daemon-reload
mount -a
findmnt --verify                        # must show no errors

# Verify
mount | grep projects                   # ro is in the options
```
> As root, `ls /mnt/projects` says Permission denied. That's normal, because it's netuser1's private home directory.

---

## node2

### 16. Root password
Use node2's console. On the Vagrant lab, don't use `vagrant ssh` for this.

1. Restart the VM from your hypervisor: in VirtualBox, **Machine > Reset**; in Proxmox, **Reset**. When the boot menu appears, press the Down arrow to stop the countdown, then Up to go back to the top entry.
2. Press `e`. Move down to the line that starts with `linux` and press `Ctrl+e` to go to the end.
3. Type a space and `init=/bin/bash`, then press `Ctrl+x`. This works on version 9 and 10.
4. At the prompt:

```bash
mount -o remount,rw /
passwd root                             # flamingo
touch /.autorelabel
exec /sbin/init
```
The VM relabels and reboots by itself. Then log in as root with `flamingo`.

### 17. Boot target
```bash
systemctl get-default                   # graphical.target
systemctl set-default multi-user.target

# Verify
systemctl get-default                   # multi-user.target
```

### Repositories
node2 has no repositories, so `dnf install` fails until you add them. On node2:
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
# Verify
dnf repolist                            # BaseOS and AppStream
```

### 18. Logical volume with XFS
Find the empty 2GB disk. Its name can change between boots:
```bash
lsblk
```
Plan the space first: 60 extents of 8MB is 480MB, and task 19 needs another 256MB, so make the LVM partition 800MB. Task 20 needs 300MB on the same disk.
```bash
# Replace sdb with your empty disk, e.g. sdc or vdb, in every command below
fdisk /dev/sdb
```
- `g` for a new GPT partition table. Only on an empty disk: it wipes everything.
- `n`, `Enter`, `Enter`, `+800M` for the LVM partition
- `n`, `Enter`, `Enter`, `+300M` for the VFAT partition (task 20)
- `p` to check, then `w` to save

```bash
lsblk                                   # partition 1 is 800M, partition 2 is 300M

# Replace sdb1 with your 800M partition
pvcreate /dev/sdb1
vgcreate -s 8M research /dev/sdb1
lvcreate -l 60 -n results research
mkfs.xfs /dev/research/results
mkdir -p /mnt/results
blkid /dev/research/results             # copy the UUID
vi /etc/fstab
```
Add this line with your UUID, then save and quit:
```
UUID=<your-uuid>  /mnt/results  xfs  defaults  0 0
```
```bash
systemctl daemon-reload
mount -a
findmnt --verify                        # must show no errors

# Verify
vgdisplay research | grep "PE Size"     # 8.00 MiB
lvs                                     # 480.00m
df -hT /mnt/results                     # xfs
```
> `findmnt --verify` shows an `[E]` line? Fix it before you reboot, or node2 may not boot.

### 19. Swap on a logical volume
```bash
lvcreate -L 256M -n swaplv research
mkswap /dev/research/swaplv
vi /etc/fstab
```
Add this line, then save and quit. A logical volume's path never changes, so it's safe here:
```
/dev/research/swaplv  swap  swap  defaults  0 0
```
```bash
systemctl daemon-reload
swapon -a
findmnt --verify                        # must show no errors

# Verify
swapon --show                           # 256M, plus any swap you already had
```

### 20. VFAT partition
You made the partition in task 18. The label must be in capitals.
```bash
dnf install -y dosfstools
lsblk                                   # find your 300M partition, e.g. sdb2 or sdc2
```
```bash
# Replace sdb2 with your 300M partition
mkfs.vfat -n USBDATA /dev/sdb2
lsblk -f                                # it must show vfat and USBDATA
mkdir -p /mnt/usbdata
vi /etc/fstab
```
Add this line, then save and quit:
```
LABEL=USBDATA  /mnt/usbdata  vfat  defaults  0 0
```
```bash
systemctl daemon-reload
mount -a
findmnt --verify                        # must show no errors

# Verify
df -hT /mnt/usbdata                     # vfat
```
> `findmnt --verify` shows an `[E]` line? Fix it before you reboot, or node2 may not boot.

### 21. Extend a logical volume
```bash
vgs datavg                              # check the free space
lvextend -r -L 600M /dev/datavg/datalv

# Verify
lvs
df -h /data
cat /data/important.txt                 # keep this file
```
> `-r` extends the filesystem at the same time. `-L 600M` is the final size. `-L +600M` would add 600MB. XFS can grow but never shrink.

### 22a. RHEL 9: Containers
Same as lab 10. Watch it in [Part 10 of the playlist](https://www.youtube.com/watch?v=iY5pFQPzZQg&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI).

As root:
```bash
dnf install -y container-tools
mkdir -p /opt/user_files
chown haruna:haruna /opt/user_files
loginctl enable-linger haruna

firewall-cmd --permanent --add-port=8000/tcp
firewall-cmd --reload
```
Log in as haruna with SSH, not `su`, or `systemctl --user` fails. The password is `flamingo`:
```bash
ssh haruna@node2
```
Then, as haruna:
```bash
mkdir ~/web
cd ~/web
curl -O http://repo.rhcsa.home/containers/Containerfile
podman build -t web_image .

podman run -d --name haruna_web -p 8000:80 \
  -v /opt/user_files:/opt/userfiles:Z web_image

mkdir -p ~/.config/systemd/user
cd ~/.config/systemd/user
podman generate systemd --name haruna_web --files --new
podman stop haruna_web
podman rm haruna_web

systemctl --user daemon-reload
systemctl --user enable --now container-haruna_web.service

# Verify
systemctl --user status container-haruna_web.service
curl http://localhost:8000              # RHCSA container works
```

### 22b. RHEL 10: Flatpak for one user
As root:
```bash
dnf install -y flatpak
```
As hadoga, with `--user` on every command:
```bash
su - hadoga
```
Wait for hadoga's prompt, then:
```bash
flatpak remote-add --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub org.mozilla.firefox

# Verify
flatpak remotes --user                  # flathub
flatpak list --user --app               # Firefox
exit
```

### 22c. RHEL 10: Systemd timer
```bash
vi /etc/systemd/system/health-check.service
```
```ini
[Unit]
Description=Health check

[Service]
Type=oneshot
ExecStart=/usr/bin/logger "Health check done"
```
```bash
vi /etc/systemd/system/health-check.timer
```
```ini
[Unit]
Description=Run health-check every 15 minutes

[Timer]
OnCalendar=*:0/15

[Install]
WantedBy=timers.target
```
Enable the **timer**, not the service:
```bash
systemctl daemon-reload
systemctl enable --now health-check.timer

# Verify
systemctl list-timers health-check.timer
systemctl start health-check.service
journalctl -n 20 | grep "Health check done"
```
> `*:0/15` means every hour, starting at minute 0, every 15 minutes.

---

## When you finish

1. **Reboot both nodes.** Everything has to survive it.
2. **Grade yourself.** As root, run `bash /root/grade-node1.sh` on node1 and `bash /root/grade-node2.sh` on node2. Keep node2 running while you grade node1, because task 14 logs in to it.
3. **Fix what failed** and grade again. Check names and paths first.
4. **Ready for more?** Try [Mock Exam 3](../mock-exam-3/exam.md).

### node2 stuck in emergency mode after a reboot?
A line in `/etc/fstab` points at something that isn't there. On the console, enter the root password (`flamingo`), then:
```bash
findmnt --verify                        # [E] shows the wrong line
lsblk -f                                # the real UUIDs and labels
```
- Wrong UUID, label or path: fix it with `vi /etc/fstab`.
- The partition has no filesystem or label: format it, as in its task. Only do this on the new partition you made.

```bash
systemctl daemon-reload
mount -a
findmnt --verify                        # must show no errors
reboot
```

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
