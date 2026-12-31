# Solutions - 06 Deploy, Configure, and Maintain Systems

> Run as root on node1.

## Task 1: Cron & at

### 1.1 Cron job for hadoga
```bash
crontab -e -u hadoga
```
Add this line, then save and quit:
```
*/2 * * * * logger "RHCSA Playlist Now Available"
```
Verify:
```bash
crontab -l -u hadoga
# wait 2 minutes, then:
journalctl | grep "RHCSA Playlist"
```

### 1.2 at job
```bash
dnf install -y at
systemctl enable --now atd
mkdir -p /at-files

at now + 2 minutes
at> echo "This job ran from at" > /at-files/at.txt
at> <Ctrl+d>

# Verify
atq                         # job is queued
# wait 2 minutes, then:
cat /at-files/at.txt
```

## Task 2: Repositories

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
dnf repolist                # BaseOS and AppStream listed
```

## Task 3: Chrony

```bash
dnf install -y chrony
vi /etc/chrony.conf
```
Put `#` in front of the `pool` line, add this line, then save and quit:
```
server server.rhel.com iburst
```
```bash
systemctl enable chronyd
systemctl restart chronyd

# Verify
chronyc sources             # server.rhel.com is listed
```

## Task 4: GRUB

```bash
vi /etc/default/grub
```
Set these lines, then save and quit. Keep the existing options in `GRUB_CMDLINE_LINUX` and add `quiet` at the end:
```
GRUB_TIMEOUT=10
GRUB_TIMEOUT_STYLE=hidden
GRUB_CMDLINE_LINUX="<existing options> quiet"
```
```bash
grub2-mkconfig -o /boot/grub2/grub.cfg --update-bls-cmdline

# Verify
grubby --info=DEFAULT | grep args     # quiet is in the list
reboot
cat /proc/cmdline                      # quiet is in the list
```

## Extra practice (no video)

## Task 5: Systemd Timer

### 5.1 The script
```bash
vi /usr/local/bin/disk-report.sh
```
Add these lines, then save and quit:
```bash
#!/bin/bash
date >> /var/log/disk-report.log
df -h / >> /var/log/disk-report.log
```
```bash
chmod +x /usr/local/bin/disk-report.sh
```

### 5.2 The service
```bash
vi /etc/systemd/system/disk-report.service
```
Add these lines, then save and quit:
```ini
[Unit]
Description=Disk usage report

[Service]
Type=oneshot
ExecStart=/usr/local/bin/disk-report.sh
```
`Type=oneshot` means the service runs the script once and finishes. Test it by hand before you add the timer:
```bash
systemctl daemon-reload
systemctl start disk-report.service
cat /var/log/disk-report.log            # the date and the usage of /
```

### 5.3 The timer
```bash
vi /etc/systemd/system/disk-report.timer
```
Add these lines, then save and quit:
```ini
[Unit]
Description=Run disk-report every day at 02:30

[Timer]
OnCalendar=*-*-* 02:30:00
Persistent=true

[Install]
WantedBy=timers.target
```
- `OnCalendar=*-*-* 02:30:00` is any year, any month, any day, at 02:30.
- `Persistent=true` runs a missed run at the next boot.
- The timer and the service have the same name, `disk-report`, so the timer starts `disk-report.service` without being told.

Not sure your `OnCalendar` line is right? Check it:
```bash
systemd-analyze calendar "*-*-* 02:30:00"      # shows the next time it matches
```

### 5.4 Enable the timer
Enable the **timer**, not the service. The timer starts the service.
```bash
systemctl daemon-reload
systemctl enable --now disk-report.timer

# Verify
systemctl list-timers disk-report.timer        # NEXT is 02:30
```

### 5.5 Every 15 minutes
```bash
vi /etc/systemd/system/disk-report.timer
```
Change the `OnCalendar` line to this, then save and quit:
```ini
OnCalendar=*:0/15
```
`*:0/15` is every hour, at minute 0 and then every 15 minutes: :00, :15, :30 and :45.
```bash
systemctl daemon-reload
systemctl restart disk-report.timer

# Verify
systemctl list-timers disk-report.timer        # NEXT is within 15 minutes
# after it runs:
cat /var/log/disk-report.log                    # a new entry
```

> Other guides use `OnUnitActiveSec=` for "every N minutes". It counts from the last time the service ran, so on its own the timer doesn't start until the service has run once. `Persistent=true` also only works with `OnCalendar`. `OnCalendar` avoids both problems.

## Task 6: Boot Target

### 6.1 Show the default
```bash
systemctl get-default
```

### 6.2 Graphical target
```bash
systemctl set-default graphical.target

# Verify
systemctl get-default                   # graphical.target
```
No desktop installed? You still get a text login after a reboot. That's normal.

### 6.3 Back to multi-user
```bash
systemctl set-default multi-user.target     # from the next boot
systemctl isolate multi-user.target         # now

# Verify
systemctl get-default                       # multi-user.target
```

`set-default` changes what happens at boot. `isolate` changes it now. You often need both.

---

**Survives a reboot?** Only if `atd` and `chronyd` are enabled and the timer (not the service) is enabled. The GRUB change only applies after `grub2-mkconfig`, and you see it on the next boot.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
