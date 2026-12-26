# RHCSA EX200 Mock Exam 3 - Solutions

Try the [exam](./exam.md) first. Run everything as root unless stated otherwise.

---

## node1

### 1. Networking
```bash
nmcli con show                          # your connection has no device: it's down
nmtui
```
On the [Vagrant RHCSA lab](../vagrant/README.md), the connection is called `lab`. Leave `Wired connection 1` alone.

1. Choose **Edit a connection**, then your connection.
2. **IPv4 CONFIGURATION:** Manual. Keep the address `192.168.70.10/24`. Gateway `192.168.70.1`, DNS server `192.168.70.5`, search domain `rhcsa.home`.
3. Tick **Automatically connect**. This is why node1 lost its network at every reboot.
4. **OK**, **Back** and **Quit**.

```bash
nmcli con up "enp1s0"                   # your connection name

# Verify
ip addr show                            # 192.168.70.10/24
nmcli con show "enp1s0" | grep autoconnect:      # yes
cat /etc/resolv.conf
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

### 2. Name resolution
```bash
vi /etc/hosts
```
Add `db.rhcsa.home` to the end of node2's line, then save and quit:
```
192.168.70.20  node2.rhcsa.home node2 db.rhcsa.home
```
```bash
# Verify
getent hosts db.rhcsa.home              # 192.168.70.20
```
> `ping` won't answer yet, because node2 doesn't boot until you do task 18.

### 3. Repositories
```bash
dnf repolist                            # AppStream is missing
dnf makecache                           # BaseOS fails: 404
vi /etc/yum.repos.d/exam.repo
```
Two mistakes to fix:
- BaseOS: the URL says `/repos/`. It should be `http://repo.rhcsa.home/repo/BaseOS/`
- AppStream: `enabled=0` should be `enabled=1`

```bash
# Verify
dnf makecache
dnf repolist                            # both are listed
```

### 4. SELinux
```bash
getenforce                              # Permissive
setenforce 1                            # now
vi /etc/selinux/config                  # after a reboot
```
Set this line, then save and quit:
```
SELINUX=enforcing
```

### 5. Password aging
```bash
vi /etc/login.defs
```
Set these lines, then save and quit:
```
PASS_MAX_DAYS   90
PASS_WARN_AGE   14
```
> This only applies to users you create after the change. For an existing user, use `chage`.

### 6. Users and groups
```bash
groupadd ops
useradd -G ops ana                      # -G: extra group
useradd -g ops ben                      # -g: primary group
passwd ana                              # flamingo
passwd ben                              # flamingo

# Verify
id ana
id ben
chage -l ana                            # maximum 90, warning 14
```

### 7. Fix a user
Look before you fix. There are three problems:
```bash
grep carla /etc/passwd                  # shell is /sbin/nologin
passwd -S carla                         # locked
chage -l carla                          # account expired
```
```bash
usermod -s /bin/bash carla
chage -E -1 carla                       # -1 means never
passwd carla                            # flamingo, this also unlocks her

# Verify
passwd -S carla                         # password set, not locked
chage -l carla                          # Account expires: never
```

### 8. Limited sudo
```bash
visudo
```
Add this line at the end, then save and quit:
```
%ops ALL=(ALL) /usr/bin/systemctl restart crond
```
```bash
# Verify
sudo -l -U ana
```
> Use the full path of the command. Get it with `which systemctl`.

### 9. File permissions
Look before you fix. Check the directory too, not only the file:
```bash
ls -ld /srv/ops                         # root root, rwxr-x---
ls -l /srv/ops/plan.txt                 # root root, rw-r-----
```
`ops` isn't the group of either one, so its members can't even enter the directory.
```bash
chgrp -R ops /srv/ops
chmod 660 /srv/ops/plan.txt

# Verify
su - ana
```
Wait for ana's prompt, then:
```bash
echo "checked" >> /srv/ops/plan.txt
cat /srv/ops/plan.txt
exit
```
> To open a file, you also need `x` on its directory. `ops` gets it here from `rwxr-x---` on `/srv/ops`.

### 10. Links
```bash
ln /opt/report.txt /opt/report-hard
ln -s /opt/report.txt /opt/report-soft

# Verify
ls -li /opt/report*                     # the hard link has the same number as report.txt
```

### 11. Shell script
```bash
vi /root/countfiles.sh
```
Add these lines, then save and quit:
```bash
#!/bin/bash
if [ "$1" = "" ]; then
    echo "Usage: ./countfiles.sh directory..."
fi

for dir in $@; do
    if [ -d $dir ]; then
        echo "$dir: $(find $dir -type f | wc -l) files"
    else
        echo "$dir: not a directory"
    fi
done
```
```bash
chmod +x /root/countfiles.sh

# Verify
cd /root
./countfiles.sh /etc /opt /etc/fstab
./countfiles.sh
```
> `$@` is everything you typed after the script name. The loop goes through them one by one.

### 12. Runaway process
```bash
top                                     # data-sync is at the top. Press q to quit
pkill data-sync
ps -ef | grep data-sync                 # it's back, with a new PID
```
Something restarts it. Check if it's a service:
```bash
systemctl status data-sync              # it's a service
systemctl disable --now data-sync

# Verify
ps -ef | grep data-sync                 # gone
```

### 13. SSH on a second port
```bash
vi /etc/ssh/sshd_config
```
Find `#Port 22` and replace it with these two lines, then save and quit:
```
Port 22
Port 2222
```
SELinux only lets sshd use port 22, so allow 2222 before you restart it:
```bash
dnf install -y policycoreutils-python-utils
semanage port -a -t ssh_port_t -p tcp 2222
systemctl restart sshd

firewall-cmd --permanent --add-port=2222/tcp
firewall-cmd --reload

# Verify
ss -tln | grep 22                       # 22 and 2222
```
From node2: `ssh -p 2222 hadoga@node1`.
> If you only add `Port 2222`, sshd stops listening on 22.

### 14. Firewall
```bash
firewall-cmd --permanent --add-service=http
firewall-cmd --permanent --remove-service=cockpit
firewall-cmd --reload

# Verify
firewall-cmd --list-all
```

### 15. SELinux boolean
```bash
getsebool -a | grep httpd | grep db     # httpd_can_network_connect_db
setsebool -P httpd_can_network_connect_db on

# Verify
semanage boolean -l | grep httpd_can_network_connect_db      # (on , on)
```
> `-P` makes it permanent. `httpd_can_network_connect` also works, but it allows every network connection, not just databases.

### 16. One-time job
```bash
dnf install -y at
systemctl enable --now atd
at 10:00 2030-01-01
```
At the `at>` prompt, type this, press `Enter`, then `Ctrl+d`:
```
logger "Happy New Decade"
```
```bash
# Verify
atq
```

### 17. Autofs home directory
```bash
useradd -u 2060 -M -b /nethome bobby
passwd bobby                            # flamingo

dnf install -y autofs nfs-utils
vi /etc/auto.master.d/nethome.autofs
```
Add this line, then save and quit:
```
/nethome  /etc/auto.nethome
```
```bash
vi /etc/auto.nethome
```
Add this line, then save and quit:
```
bobby  -rw,sync  repo.rhcsa.home:/home/bobby
```
```bash
systemctl enable --now autofs

# Verify
su - bobby
```
Wait for bobby's prompt, then:
```bash
pwd                                     # /nethome/bobby
exit
```

---

## node2

### 18. node2 doesn't boot
On the console, node2 waits about 90 seconds for a disk that doesn't exist. Then it stops in emergency mode and asks for the root password, which you don't have. So fix both problems in one go.

1. Restart the VM from your hypervisor: in VirtualBox, **Machine > Reset**; in Proxmox, **Reset**. When the boot menu appears, press the Down arrow to stop the countdown, then Up to go back to the top entry.
2. Press `e`. Move down to the line that starts with `linux` and press `Ctrl+e` to go to the end.
3. Type a space and `init=/bin/bash`, then press `Ctrl+x`.
4. At the prompt:

```bash
mount -o remount,rw /
passwd root                             # flamingo
vi /etc/fstab
```
The `/archive` line has a UUID that no disk has. Replace the whole line with this, then save and quit:
```
/dev/datavg/archivelv  /archive  ext4  defaults  0 0
```
```bash
touch /.autorelabel
exec /sbin/init
```
The VM relabels and reboots by itself. Then log in as root with `flamingo`.
```bash
# Verify
df -h /archive
cat /archive/important.txt              # keep this file
```
> Fixing only the password isn't enough. The relabel needs a normal boot, and the bad fstab line still stops it. After you change fstab, always run `mount -a` before you reboot, so you see the mistake while you can still fix it.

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

### 19. Extend a full volume group
Find the empty 2GB disk. Its name can change between boots:
```bash
lsblk
vgs datavg                              # about 120MB free, not enough
```
Tasks 19 and 20 share this disk, so make all three partitions now:
```bash
# Replace sdb with your empty disk, e.g. sdc or vdb, in every command below
fdisk /dev/sdb
```
- `g` for a new GPT partition table. Only on an empty disk: it wipes everything.
- `n`, `Enter`, `Enter`, `+400M` for this task
- `n`, `Enter`, `Enter`, `+300M` for the swap
- `n`, `Enter`, `Enter`, `+700M` for the volume group `media`
- `p` to check, then `w` to save

```bash
lsblk                                   # partitions 1, 2 and 3 are 400M, 300M and 700M

# Replace sdb1 with your 400M partition
pvcreate /dev/sdb1
vgextend datavg /dev/sdb1
lvextend -r -L 1300M /dev/datavg/archivelv

# Verify
lvs
df -h /archive
cat /archive/important.txt              # keep this file
```

### 20. Swap and a new volume group
The swap:
```bash
# Replace sdb2 with your 300M partition
mkswap /dev/sdb2
blkid /dev/sdb2                         # copy the UUID
```
The volume group. 20 extents of 32MB is 640MB, which fits in 700MB:
```bash
# Replace sdb3 with your 700M partition
pvcreate /dev/sdb3
vgcreate -s 32M media /dev/sdb3
lvcreate -l 20 -n videos media
mkfs.ext4 -L VIDEOS /dev/media/videos
lsblk -f                                # videos must show ext4 and VIDEOS
mkdir -p /mnt/videos
vi /etc/fstab
```
Add these lines with your UUID, then save and quit:
```
UUID=<your-uuid>  swap  swap  defaults  0 0
LABEL=VIDEOS  /mnt/videos  ext4  defaults  0 0
```
```bash
systemctl daemon-reload
swapon -a
mount -a
findmnt --verify                        # must show no errors

# Verify
swapon --show                           # 300M, plus any swap you already had
df -hT /mnt/videos                      # ext4
```
> `findmnt --verify` shows an `[E]` line? Fix it before you reboot, or node2 may not boot.

### 21. Boot loader
```bash
vi /etc/default/grub
```
Set this line, then save and quit:
```
GRUB_TIMEOUT=10
```
```bash
grub2-mkconfig -o /boot/grub2/grub.cfg

# Verify
reboot                                  # the menu now counts down from 10
```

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

### 22b. RHEL 10: Flatpak
```bash
dnf install -y flatpak
flatpak remote-add apps https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y apps org.gnome.Calculator

# Verify
flatpak remotes                         # apps  system
flatpak list --app                      # Calculator
```

### 22c. RHEL 10: Fix a systemd timer
Test the service first, then the timer:
```bash
systemctl start cleanup.service         # fails
systemctl status cleanup.service        # Permission denied
ls -l /usr/local/bin/cleanup.sh         # not executable
chmod +x /usr/local/bin/cleanup.sh
systemctl start cleanup.service         # works

systemctl cat cleanup.timer
```
The timer has four problems: it starts `clean-up.service`, which doesn't exist, it runs every day, it skips missed runs, and it has no `[Install]` section, so it can't be enabled.
```bash
vi /etc/systemd/system/cleanup.timer
```
Change it to this, then save and quit:
```ini
[Unit]
Description=Run the weekly cleanup

[Timer]
OnCalendar=Sun *-*-* 03:00:00
Persistent=true
Unit=cleanup.service

[Install]
WantedBy=timers.target
```
```bash
systemctl daemon-reload
systemctl enable --now cleanup.timer

# Verify
systemctl list-timers cleanup.timer     # NEXT is Sunday at 03:00
```

---

## When you finish

1. **Reboot both nodes.** Everything has to survive it.
2. **Grade yourself.** As root, run `bash /root/grade-node1.sh` on node1 and `bash /root/grade-node2.sh` on node2.
3. **Fix what failed** and grade again. Check names and paths first.
4. **Passed all three mock exams?** Read the [exam day tips](../docs/exam-day.md).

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
