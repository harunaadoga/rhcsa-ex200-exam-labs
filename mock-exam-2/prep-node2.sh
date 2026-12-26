#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 2: node2 prep. Run as root on node2, on a clean snapshot.
# WARNING: wipes the empty 1GB disk.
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
id hadoga >/dev/null 2>&1 || { echo "No user hadoga. See step 3 of the setup guide."; exit 1; }
echo "Using $DISK"

# Save the grader now, while there is internet
curl -sf -o /root/grade-node2.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam-2/grade-node2.sh

# Hostnames
hostnamectl set-hostname node2.rhcsa.home
sed -i '/rhcsa\.home/d' /etc/hosts
cat >> /etc/hosts << 'HOSTS'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1 alpha.rhcsa.home
192.168.70.20  node2.rhcsa.home node2
HOSTS

# Task 14: some cloud images turn off SSH passwords, and ssh-copy-id needs one
if sshd -T | grep -qx 'passwordauthentication no'; then
    echo "PasswordAuthentication yes" > /etc/ssh/sshd_config.d/00-exam.conf
    systemctl restart sshd
fi

# Task 17: wrong default target
systemctl set-default graphical.target

# Task 21: existing logical volume to extend, with data on it
wipefs -a "$DISK"
pvcreate "$DISK"
vgcreate datavg "$DISK"
lvcreate -y -L 352M -n datalv datavg
mkfs.xfs /dev/datavg/datalv
mkdir -p /data
echo "/dev/datavg/datalv  /data  xfs  defaults  0 0" >> /etc/fstab
systemctl daemon-reload
mount -a
echo "keep this file" > /data/important.txt

# Task 22a (RHEL 9): container user
id haruna >/dev/null 2>&1 || useradd haruna
echo "haruna:flamingo" | chpasswd

# Turn off the node's own repos, like the real exam
if command -v subscription-manager >/dev/null; then
    subscription-manager config --rhsm.manage_repos=0
fi
mkdir -p /root/repos-backup
mv /etc/yum.repos.d/*.repo /root/repos-backup/ 2>/dev/null || true
dnf clean all

echo "node2 ready for mock exam 2"
