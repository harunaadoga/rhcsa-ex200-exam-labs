# RHCSA Quick Practice: 40 Questions

Short questions, straight from the exam objectives. Try each one, then click **Answer**.

**Not here:** NFS and autofs need a second server. Practise them in [lab 05](../exam_objectives/05-file-systems/tasks.md) and the [mock exams](../README.md#mock-exams).

These are practice questions based on the public objectives. They are not real exam questions.

## Setup

You need **one VM**. There's no script to run.

1. **Already built the lab?** Use `node1`, it has everything you need.<br>
   **Starting from nothing?** Create one VM with RHEL, Rocky Linux or AlmaLinux 9 or 10, with internet access. The [setup guide](../mock-exam/setup.md) shows how.
2. **Add an empty 2GB disk** to the VM. Questions 12 to 17 use it. `node1` already has one.
3. **Take a snapshot**, so you can start again.
4. **Log in and become root:**

```bash
sudo -i
```

That's it. Start with question 1, and do everything as root unless the question says otherwise.

> **On RHEL?** `dnf` needs your free subscription. Don't have one? Do question 24 first.


## Essential tools
Watch: [▶ Part 1](https://www.youtube.com/watch?v=Nf5Q1kMw6cM&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**1.** Save every line of `/etc/passwd` that ends with `nologin` to `/root/nologin.txt`. Then run `ls /etc/nothere`, and save the error to `/root/errors.txt`.

<details><summary>Answer</summary>

```bash
grep 'nologin$' /etc/passwd > /root/nologin.txt
ls /etc/nothere 2> /root/errors.txt

# Verify
cat /root/nologin.txt
cat /root/errors.txt                    # No such file or directory
```
> `$` is the end of the line. `>` saves the output, `2>` saves the errors.
</details>

**2.** Create a bzip2-compressed archive of `/etc/ssh` called `/root/ssh.tar.bz2`. Then extract it into `/root/restore`.

<details><summary>Answer</summary>

```bash
dnf install -y bzip2
tar -cjf /root/ssh.tar.bz2 /etc/ssh
mkdir /root/restore
tar -xf /root/ssh.tar.bz2 -C /root/restore

# Verify
ls /root/restore/etc/ssh
```
> `j` is bzip2, `z` is gzip. `-C` is the folder to extract into.
</details>

**3.** Save your hostname to `/root/notes.txt`. Create a hard link to it called `/root/notes-hard`, and a soft link called `/root/notes-soft`.

<details><summary>Answer</summary>

```bash
hostname > /root/notes.txt
ln /root/notes.txt /root/notes-hard
ln -s /root/notes.txt /root/notes-soft

# Verify
ls -li /root/notes*                     # the hard link has the same first number
```
</details>

**4.** There are two man pages called `passwd`: one for the command, one for the file `/etc/passwd`. Open the one for the file.

<details><summary>Answer</summary>

```bash
man -k passwd                           # look for passwd (5)
man 5 passwd
```
> `man -k` finds nothing? Run `mandb` first.
</details>


## Shell scripts
Watch: [▶ Part 2](https://www.youtube.com/watch?v=EzkUlseWso4&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**5.** Create `/root/checkfile.sh`. It takes a path, and prints `exists` or `missing`. With no path, it prints `Usage: ./checkfile.sh path`.

<details><summary>Answer</summary>

```bash
vi /root/checkfile.sh
```
```bash
#!/bin/bash
if [ "$1" = "" ]; then
    echo "Usage: ./checkfile.sh path"
elif [ -e "$1" ]; then
    echo "exists"
else
    echo "missing"
fi
```
```bash
chmod +x /root/checkfile.sh

# Verify
cd /root
./checkfile.sh /etc/passwd              # exists
./checkfile.sh /etc/nothere             # missing
./checkfile.sh
```
</details>

**6.** Create `/root/uids.sh`. It uses a loop to print the UID of `root`, `bin` and `daemon`, like this: `root has UID 0`.

<details><summary>Answer</summary>

```bash
vi /root/uids.sh
```
```bash
#!/bin/bash
for user in root bin daemon; do
    echo "$user has UID $(id -u $user)"
done
```
```bash
chmod +x /root/uids.sh

# Verify
/root/uids.sh
```
> `$( )` runs a command and uses its output.
</details>


## Running systems
Watch: [▶ Part 3](https://www.youtube.com/watch?v=aeDBzawCJiI&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**7.** Run `sha1sum /dev/zero &` to make the CPU busy. Find the process that uses the most CPU, and kill it.

<details><summary>Answer</summary>

```bash
top                                     # the top line. Note the PID, press q
kill <PID>

# Verify
pgrep sha1sum                           # nothing
```
> Still running? `kill -9 <PID>` forces it.
</details>

**8.** Start `sleep 1000` in the background with a niceness of 10. Then change it to 5.

<details><summary>Answer</summary>

```bash
nice -n 10 sleep 1000 &
pgrep sleep                             # note the PID
renice -n 5 -p <PID>

# Verify
ps -o pid,ni,cmd -C sleep               # NI is 5
```
</details>

**9.** Set the tuning profile your system recommends.

<details><summary>Answer</summary>

```bash
dnf install -y tuned
systemctl enable --now tuned
tuned-adm recommend                     # e.g. virtual-guest
tuned-adm profile virtual-guest         # use the one it recommends

# Verify
tuned-adm active
```
</details>

**10.** Keep the system journal after a reboot. Then show only the errors since the last boot.

<details><summary>Answer</summary>

```bash
mkdir -p /var/log/journal
systemctl restart systemd-journald
journalctl --flush

journalctl -b -p err

# Verify
ls /var/log/journal                     # a folder with a long name
```
</details>

**11.** You've lost the root password. Set it to `flamingo`. Use the console.

<details><summary>Answer</summary>

1. Restart the VM. At the boot menu, press `e`.
2. Go to the line that starts with `linux`, press `Ctrl+e`, add a space and `init=/bin/bash`, then press `Ctrl+x`.
3. At the prompt:

```bash
mount -o remount,rw /
passwd root
touch /.autorelabel
exec /sbin/init
```
The relabel takes a few minutes, then the VM reboots by itself. Log in as root to check.
> Forget `/.autorelabel` and you may not be able to log in, because of SELinux.
</details>


## Storage
Watch: [▶ Part 4](https://www.youtube.com/watch?v=5jbNvO2RR1U&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

Do 12 to 17 in order, on your empty 2GB disk. Run `lsblk` first to find its name. The answers use `/dev/sdb`, so **replace `sdb` with your own disk**.

**12.** On the empty disk, create a GPT partition table, a 1GB partition and a 500MB partition.

<details><summary>Answer</summary>

```bash
lsblk                                   # find your empty 2GB disk
```
```bash
# Replace sdb with your empty disk
fdisk /dev/sdb
```
- `g` for GPT. Only on an empty disk: it wipes everything.
- `n`, `Enter`, `Enter`, `+1G`
- `n`, `Enter`, `Enter`, `+500M`
- `w` to save

```bash
# Verify
lsblk
```
</details>

**13.** On the 1GB partition, create a volume group `labvg` with 8MB extents, and a logical volume `lablv` with 50 extents.

<details><summary>Answer</summary>

```bash
# Replace sdb1 with your 1GB partition
pvcreate /dev/sdb1
vgcreate -s 8M labvg /dev/sdb1
lvcreate -l 50 -n lablv labvg

# Verify
lvs                                     # lablv is 400MB
```
> `-s` is the extent size. `-l` counts extents, `-L` is a size like `400M`.
</details>

**14.** Format `lablv` as ext4, and mount it at `/mnt/lab` by UUID, so it's there after a reboot.

<details><summary>Answer</summary>

```bash
mkfs.ext4 /dev/labvg/lablv
mkdir -p /mnt/lab
blkid /dev/labvg/lablv                  # copy the UUID
vi /etc/fstab
```
Add this line with your UUID:
```
UUID=<your-uuid>  /mnt/lab  ext4  defaults  0 0
```
```bash
systemctl daemon-reload
mount -a

# Verify
findmnt --verify                        # must show no errors
df -hT /mnt/lab
```
</details>

**15.** Use the 500MB partition as extra swap, by UUID. Don't touch the swap you already have.

<details><summary>Answer</summary>

```bash
# Replace sdb2 with your 500MB partition
mkswap /dev/sdb2                        # copy the UUID it prints
vi /etc/fstab
```
Add this line with your UUID:
```
UUID=<your-uuid>  swap  swap  defaults  0 0
```
```bash
systemctl daemon-reload
swapon -a

# Verify
findmnt --verify
swapon --show
```
</details>


## File systems
Watch: [▶ Part 5](https://www.youtube.com/watch?v=SCwQ7XLsyVo&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**16.** Extend `lablv` and its filesystem to 600MB, without losing any data.

<details><summary>Answer</summary>

```bash
lvextend -r -L 600M /dev/labvg/lablv

# Verify
lvs
df -h /mnt/lab
```
> `-r` extends the filesystem too. `600M` is the final size, `+600M` would add 600MB.
</details>

**17.** In `labvg`, create a 320MB logical volume `xfslv`. Format it as XFS with the label `XDATA`, and mount it at `/mnt/xdata` by label, so it's there after a reboot.

<details><summary>Answer</summary>

```bash
lvcreate -L 320M -n xfslv labvg
mkfs.xfs -L XDATA /dev/labvg/xfslv
mkdir -p /mnt/xdata
vi /etc/fstab
```
Add this line:
```
LABEL=XDATA  /mnt/xdata  xfs  defaults  0 0
```
```bash
systemctl daemon-reload
mount -a

# Verify
findmnt --verify                        # must show no errors
df -hT /mnt/xdata
```
</details>

**18.** Run this first:
```bash
mkdir -p /srv/docs
echo "hello" > /srv/docs/plan.txt
chmod 700 /srv/docs
```
Now make `plan.txt` readable by every user. Only root can change it.

<details><summary>Answer</summary>

```bash
ls -ld /srv/docs                        # rwx------, so nobody else can get in
chmod 755 /srv/docs
chmod 644 /srv/docs/plan.txt

# Verify
ls -ld /srv/docs                        # rwxr-xr-x
ls -l /srv/docs/plan.txt                # rw-r--r--
```
> To read a file, you also need `x` on its directory.
</details>


## Deploy and maintain
Watch: [▶ Part 6](https://www.youtube.com/watch?v=Lb70UqXPmJs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**19.** As root, run `logger "weekly check"` every Sunday at 02:15, with cron.

<details><summary>Answer</summary>

```bash
crontab -e
```
Add this line:
```
15 2 * * 0 logger "weekly check"
```
```bash
# Verify
crontab -l
```
> Forgot the order of the fields? `cat /etc/crontab` shows it.
</details>

**20.** Run `logger "one time"` once, 5 minutes from now.

<details><summary>Answer</summary>

```bash
dnf install -y at
systemctl enable --now atd
at now + 5 minutes
```
Type `logger "one time"`, press `Enter`, then `Ctrl+d`.
```bash
# Verify
atq
```
</details>

**21.** Use `time.cloudflare.com` as your only time server.

<details><summary>Answer</summary>

```bash
vi /etc/chrony.conf
```
Put a `#` in front of every line that starts with `pool`, `server` or `sourcedir`. Then add:
```
server time.cloudflare.com iburst
```
```bash
systemctl enable --now chronyd
systemctl restart chronyd

# Verify
chronyc sources
```
</details>

**22.** Make the system boot into the multi-user target. Then switch to it now, without a reboot.

<details><summary>Answer</summary>

```bash
systemctl set-default multi-user.target
systemctl isolate multi-user.target

# Verify
systemctl get-default
```
</details>

**23.** Make the boot menu wait 8 seconds.

<details><summary>Answer</summary>

```bash
vi /etc/default/grub
```
Change this line:
```
GRUB_TIMEOUT=8
```
```bash
grub2-mkconfig -o /boot/grub2/grub.cfg
```
Reboot to check.
</details>

**24.** Put your RHEL, Rocky or AlmaLinux DVD in the VM. Mount it at `/mnt/dvd`, and use it as the repository for BaseOS and AppStream.

<details><summary>Answer</summary>

```bash
mkdir -p /mnt/dvd
mount /dev/sr0 /mnt/dvd
vi /etc/yum.repos.d/dvd.repo
```
Add these lines:
```ini
[dvd-BaseOS]
name=DVD BaseOS
baseurl=file:///mnt/dvd/BaseOS
enabled=1
gpgcheck=0

[dvd-AppStream]
name=DVD AppStream
baseurl=file:///mnt/dvd/AppStream
enabled=1
gpgcheck=0
```
```bash
# Verify
dnf repolist
```
> This mount is gone after a reboot. Delete `dvd.repo` when you finish, or `dnf` will complain.
</details>


## Networking
Watch: [▶ Part 7](https://www.youtube.com/watch?v=49mL0AZnpxM&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**25.** Add a second IPv4 address, `10.10.10.5/24`, to your connection. Keep the one you have.

<details><summary>Answer</summary>

```bash
nmcli con show                          # find your connection name
```
```bash
# Replace enp1s0 with your connection name
nmcli con mod "enp1s0" +ipv4.addresses 10.10.10.5/24
nmcli con up "enp1s0"

# Verify
ip a                                    # both addresses
```
> The `+` adds. Without it, you replace the address.
</details>

**26.** Make the name `web.lab.local` point to `10.10.10.5`, on this system only.

<details><summary>Answer</summary>

```bash
vi /etc/hosts
```
Add this line:
```
10.10.10.5  web.lab.local
```
```bash
# Verify
ping -c 2 web.lab.local
```
</details>

**27.** Allow HTTPS and port 8282/tcp through the firewall, now and after a reboot.

<details><summary>Answer</summary>

```bash
firewall-cmd --permanent --add-service=https
firewall-cmd --permanent --add-port=8282/tcp
firewall-cmd --reload

# Verify
firewall-cmd --list-all
```
</details>


## Users and groups
Watch: [▶ Part 8](https://www.youtube.com/watch?v=VzyppUlTXFs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

Do these in order.

**28.** Create user `lara` with UID 3500 and password `flamingo`. Her account expires on 31 December 2030.

<details><summary>Answer</summary>

```bash
useradd -u 3500 -e 2030-12-31 lara
passwd lara

# Verify
id lara
chage -l lara
```
</details>

**29.** Create group `ops` with GID 6000. Add `lara` to it, and keep her other groups.

<details><summary>Answer</summary>

```bash
groupadd -g 6000 ops
usermod -aG ops lara

# Verify
id lara
```
> `-aG` adds a group. `-G` on its own removes her from the others.
</details>

**30.** `lara` must change her password every 30 days, with a warning 5 days before.

<details><summary>Answer</summary>

```bash
chage -M 30 -W 5 lara

# Verify
chage -l lara
```
</details>

**31.** Let `lara` run any command as root with `sudo`, using her own password.

<details><summary>Answer</summary>

```bash
visudo
```
Add this line at the end:
```
lara ALL=(ALL) ALL
```
```bash
# Verify
su - lara
```
Wait for lara's prompt, then:
```bash
sudo whoami                             # root
exit
```
</details>


## Security
Watch: [▶ Part 9](https://www.youtube.com/watch?v=Ks82UfTHEw8&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**32.** Every new file `lara` creates must be private: no permissions for the group or others.

<details><summary>Answer</summary>

```bash
vi /home/lara/.bashrc
```
Add this line at the end:
```
umask 077
```
```bash
# Verify
su - lara
```
Wait for lara's prompt, then:
```bash
touch private
ls -l private                           # rw-------
exit
```
</details>

**33.** Let `lara` log in to this system over SSH with a key, not a password. Create the key as root.

<details><summary>Answer</summary>

```bash
ssh-keygen                              # press Enter for all prompts
```
```bash
ssh-copy-id lara@localhost              # her password, once
```
```bash
# Verify
ssh lara@localhost whoami               # lara, and no password asked
```
</details>

**34.** Make sure SELinux is enforcing, now and after a reboot.

<details><summary>Answer</summary>

```bash
setenforce 1
vi /etc/selinux/config
```
Change this line:
```
SELINUX=enforcing
```
```bash
# Verify
getenforce
```
</details>

**35.** Run this first:
```bash
dnf install -y httpd
systemctl enable --now httpd
echo "it works" > /root/index.html
mv /root/index.html /var/www/html/
```
`curl http://localhost` doesn't show `it works`. Fix it, with SELinux still enforcing.

<details><summary>Answer</summary>

```bash
ls -Z /var/www/html                     # admin_home_t, the wrong context
restorecon -Rv /var/www/html

# Verify
curl http://localhost                   # it works
```
> `mv` keeps the old context. `restorecon` puts the right one back.
</details>

**36.** Make httpd listen on port 8282 instead of 80, with SELinux still enforcing.

<details><summary>Answer</summary>

```bash
vi /etc/httpd/conf/httpd.conf
```
Change `Listen 80` to:
```
Listen 8282
```
```bash
semanage port -a -t http_port_t -p tcp 8282
systemctl restart httpd

# Verify
curl http://localhost:8282
```
> No `semanage`? `dnf install -y policycoreutils-python-utils`.
</details>

**37.** Let httpd serve pages from users' home directories, with an SELinux boolean. It must survive a reboot.

<details><summary>Answer</summary>

```bash
getsebool -a | grep httpd_enable        # find the one for home directories
setsebool -P httpd_enable_homedirs on

# Verify
getsebool httpd_enable_homedirs         # on
```
> Without `-P`, it's gone after a reboot.
</details>


## Only for your exam version
38 and 39 are RHEL 10: [▶ Part 11](https://www.youtube.com/watch?v=uQLkdbPYxcY&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI) | [▶ Part 6](https://www.youtube.com/watch?v=Lb70UqXPmJs&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI). 40 is RHEL 9: [▶ Part 10](https://www.youtube.com/watch?v=iY5pFQPzZQg&list=PLiI_-JOspy6FuSPXSipE0xE4oC2XXYyuI)

**38.** **RHEL 10.** Add Flathub (`https://dl.flathub.org/repo/flathub.flatpakrepo`) as a Flatpak remote called `flathub`, for all users. Install the app `org.gnome.TextEditor`.

<details><summary>Answer</summary>

```bash
dnf install -y flatpak
flatpak remote-add flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub org.gnome.TextEditor

# Verify
flatpak remotes
flatpak list --app
```
</details>

**39.** **RHEL 10.** Run `logger "timer works"` every hour with a systemd timer called `hello`.

<details><summary>Answer</summary>

```bash
vi /etc/systemd/system/hello.service
```
```ini
[Service]
Type=oneshot
ExecStart=/usr/bin/logger "timer works"
```
```bash
vi /etc/systemd/system/hello.timer
```
```ini
[Timer]
OnCalendar=hourly

[Install]
WantedBy=timers.target
```
```bash
systemctl daemon-reload
systemctl enable --now hello.timer

# Verify
systemctl list-timers hello.timer
```
> Enable the timer, not the service.
</details>

**40.** **RHEL 9.** As a normal user, run a container called `web` in the background from `registry.access.redhat.com/ubi9/httpd-24`. Map port 8080 on the host to 8080 in the container.

<details><summary>Answer</summary>

```bash
podman pull registry.access.redhat.com/ubi9/httpd-24
podman run -d --name web -p 8080:8080 registry.access.redhat.com/ubi9/httpd-24

# Verify
podman ps
curl http://localhost:8080              # a test page
```
> `podman` missing? As root: `dnf install -y container-tools`.
</details>


---

**Done with all 40?** Take [Mock Exam 1](../mock-exam/exam.md): 21 tasks in 3 hours, and it marks your work.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
