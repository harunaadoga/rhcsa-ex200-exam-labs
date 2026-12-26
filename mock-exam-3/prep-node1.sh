#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 3: node1 prep. Run as root on node1, on a clean snapshot.
# Reading this file gives away the answers to several tasks.
set -e

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

# Check the lab address first, before changing anything
DEV=$(ip -4 -o addr show | awk '/ 192\.168\.70\.10\// {print $2; exit}')
if [ -z "$DEV" ]; then
    echo "node1 doesn't have 192.168.70.10. Revert to your clean snapshot and try again."
    exit 1
fi

# Save the grader now, while there is internet
curl -sf -o /root/grade-node1.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-3/grade-node1.sh

# Hostnames
hostnamectl set-hostname node1.rhcsa.home
sed -i '/rhcsa\.home/d' /etc/hosts
cat >> /etc/hosts << 'HOSTS'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1
192.168.70.20  node2.rhcsa.home node2
HOSTS

# Turn off the node's own repos, like the real exam
if command -v subscription-manager >/dev/null; then
    subscription-manager config --rhsm.manage_repos=0
fi
mkdir -p /root/repos-backup
mv /etc/yum.repos.d/*.repo /root/repos-backup/ 2>/dev/null || true
dnf clean all

# Task 3: broken repo file
cat > /etc/yum.repos.d/exam.repo << 'REPO'
[BaseOS]
name=BaseOS
baseurl=http://repo.rhcsa.home/repos/BaseOS/
enabled=1
gpgcheck=0

[AppStream]
name=AppStream
baseurl=http://repo.rhcsa.home/repo/AppStream/
enabled=0
gpgcheck=0
REPO

# Task 4: SELinux not enforcing
sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
setenforce 0

# Task 7: a user who can't log in
useradd -s /sbin/nologin carla
echo "carla:unknown123" | chpasswd
usermod -L carla
chage -E 2020-01-01 carla

# Task 9: a file that the group can't open
mkdir -p /srv/ops
echo "maintenance plan" > /srv/ops/plan.txt
chown -R root:root /srv/ops
chmod 750 /srv/ops
chmod 640 /srv/ops/plan.txt

# Task 10: file for the links
echo "yearly report" > /opt/report.txt

# Task 12: a service that burns CPU (kept slow, so the VM stays usable)
cat > /usr/local/bin/data-sync << 'SYNC'
#!/bin/bash
while :; do :; done
SYNC
chmod 755 /usr/local/bin/data-sync
cat > /etc/systemd/system/data-sync.service << 'UNIT'
[Unit]
Description=Data sync

[Service]
ExecStart=/usr/local/bin/data-sync
Restart=always
CPUQuota=60%

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now data-sync.service

# Task 14: cockpit open in the firewall
firewall-cmd --permanent --add-service=cockpit >/dev/null
firewall-cmd --permanent --remove-service=http >/dev/null 2>&1 || true
firewall-cmd --reload

# Task 1: the connection doesn't start by itself
CON=$(nmcli -g GENERAL.CONNECTION device show "$DEV")
nmcli con mod "$CON" connection.autoconnect no ipv4.gateway "" ipv4.dns "" ipv4.dns-search ""

echo "node1 ready for mock exam 3"
echo "node1 loses its network in 10 seconds. Continue on node1's VM console."
systemd-run --on-active=10 /usr/bin/nmcli con down "$CON" >/dev/null 2>&1
