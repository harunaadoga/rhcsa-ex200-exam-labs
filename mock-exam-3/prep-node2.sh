#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 3: node2 prep. Run as root on node2, on a clean snapshot.
# WARNING: wipes the empty 1GB disk, and leaves node2 unable to boot normally. That's task 18.
# Reading this file gives away the answers to several tasks.
set -e

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

# Find the empty 1GB disk, whatever the hypervisor calls it
DISK=$(lsblk -dnbpo NAME,SIZE,TYPE | awk '$3=="disk" && $2>=1000000000 && $2<=1100000000 {print $1; exit}')
if [ -z "$DISK" ]; then
    echo "No 1GB disk found. Add a 1GB disk to node2 and run this again."
    exit 1
fi
if [ "$(lsblk -n "$DISK" | wc -l)" -ne 1 ]; then
    echo "$DISK is not empty. Revert to your clean snapshot and try again."
    exit 1
fi
echo "Using $DISK"

# Save the grader now, while there is internet
curl -sf -o /root/grade-node2.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-3/grade-node2.sh

# Hostnames
hostnamectl set-hostname node2.rhcsa.home
sed -i '/rhcsa\.home/d' /etc/hosts
cat >> /etc/hosts << 'HOSTS'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1
192.168.70.20  node2.rhcsa.home node2
HOSTS

# Tasks 18 and 19: a logical volume with data on it
wipefs -a "$DISK"
pvcreate "$DISK"
vgcreate datavg "$DISK"
lvcreate -y -L 900M -n archivelv datavg
mkfs.ext4 /dev/datavg/archivelv
mkdir -p /archive
mount /dev/datavg/archivelv /archive
echo "keep this file" > /archive/important.txt
umount /archive

# Task 22a (RHEL 9): container user
id haruna >/dev/null 2>&1 || useradd haruna
echo "haruna:flamingo" | chpasswd

# Task 22c (RHEL 10): a timer that doesn't work
cat > /usr/local/bin/cleanup.sh << 'CLEAN'
#!/bin/bash
logger "Cleanup done"
CLEAN
chmod 644 /usr/local/bin/cleanup.sh
cat > /etc/systemd/system/cleanup.service << 'UNIT'
[Unit]
Description=Weekly cleanup

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cleanup.sh
UNIT
cat > /etc/systemd/system/cleanup.timer << 'UNIT'
[Unit]
Description=Run the weekly cleanup

[Timer]
OnCalendar=*-*-* 03:00:00
Unit=clean-up.service
UNIT
systemctl daemon-reload

# Turn off the node's own repos, like the real exam
if command -v subscription-manager >/dev/null; then
    subscription-manager config --rhsm.manage_repos=0
fi
mkdir -p /root/repos-backup
mv /etc/yum.repos.d/*.repo /root/repos-backup/ 2>/dev/null || true
dnf clean all

# Task 18: an fstab line that stops the boot. This UUID doesn't exist.
echo "UUID=$(cat /proc/sys/kernel/random/uuid)  /archive  ext4  defaults  0 0" >> /etc/fstab

echo "node2 ready for mock exam 3"
echo "node2 reboots in 10 seconds. Continue on node2's VM console."
systemd-run --on-active=10 /usr/bin/systemctl reboot >/dev/null 2>&1
