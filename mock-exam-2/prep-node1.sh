#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 2: node1 prep. Run as root on node1, on a clean snapshot.
set -e

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

# Check the lab address first, before changing anything
DEV=$(ip -4 -o addr show | awk '/ 192\.168\.70\.10\// {print $2; exit}')
if [ -z "$DEV" ]; then
    echo "node1 doesn't have 192.168.70.10. Revert to your clean snapshot and try again."
    exit 1
fi

# Save the grader now, while there is internet
curl -sf -o /root/grade-node1.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-2/grade-node1.sh

# Hostnames
hostnamectl set-hostname node1.rhcsa.home
sed -i '/rhcsa\.home/d' /etc/hosts
cat >> /etc/hosts << 'HOSTS'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1 alpha.rhcsa.home
192.168.70.20  node2.rhcsa.home node2
HOSTS

# Temporary repos so this script can install packages (removed below)
cat > /etc/yum.repos.d/prep.repo << 'REPO'
[prep-baseos]
name=prep-baseos
baseurl=http://repo.rhcsa.home/repo/BaseOS/
gpgcheck=0
[prep-appstream]
name=prep-appstream
baseurl=http://repo.rhcsa.home/repo/AppStream/
gpgcheck=0
REPO
dnf install -y httpd words tree
rpm -q zip >/dev/null && dnf remove -y zip

# Task 7: files of different sizes
mkdir -p /opt/projects/alpha/old /opt/projects/beta
truncate -s 1M  /opt/projects/notes.dat
truncate -s 4M  /opt/projects/alpha/small.img
truncate -s 8M  /opt/projects/alpha/disk.img
truncate -s 12M /opt/projects/alpha/old/backup.img
truncate -s 20M /opt/projects/beta/video.dat

# Task 12: logs only in memory
rm -rf /var/log/journal
systemctl restart systemd-journald

# Task 13: website with the wrong SELinux context
mkdir -p /var/www/site
echo "exam two works" > /var/www/site/index.html
chcon -R -t user_home_t /var/www/site
cat > /etc/httpd/conf.d/site.conf << 'CONF'
DocumentRoot "/var/www/site"
<Directory "/var/www/site">
    Require all granted
</Directory>
CONF
systemctl disable --now httpd
firewall-cmd --permanent --remove-service=http >/dev/null 2>&1 || true
firewall-cmd --reload

rm -f /etc/yum.repos.d/prep.repo

# Turn off the node's own repos, like the real exam
if command -v subscription-manager >/dev/null; then
    subscription-manager config --rhsm.manage_repos=0
fi
mkdir -p /root/repos-backup
mv /etc/yum.repos.d/*.repo /root/repos-backup/ 2>/dev/null || true
dnf clean all

# Task 1: move node1 off the lab network. The exam starts on the console.
CON=$(nmcli -g GENERAL.CONNECTION device show "$DEV")
nmcli con mod "$CON" ipv4.method manual ipv4.addresses 10.0.0.10/24 ipv4.gateway "" ipv4.dns "" ipv4.dns-search ""

echo "node1 ready for mock exam 2"
echo "node1 leaves the lab network in 10 seconds. Continue on node1's VM console."
systemd-run --on-active=10 /usr/bin/nmcli con up "$CON" >/dev/null 2>&1
