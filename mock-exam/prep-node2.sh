#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam: node2 prep. Run as root on node2 after setup-repo.sh.
# WARNING: wipes the empty 1GB disk (/dev/sdc or /dev/vdc).
set -e

# Find the empty 1GB disk, whatever the hypervisor calls it
DISK=$(lsblk -dnbpo NAME,SIZE,TYPE | awk '$3=="disk" && $2>=1000000000 && $2<=1100000000 {print $1; exit}')
if [ -z "$DISK" ]; then
    echo "No 1GB disk found. Add a 1GB disk to node2 and run this again."
    exit 1
fi
if [ "$(lsblk -n "$DISK" | wc -l)" -ne 1 ]; then
    echo "$DISK is not empty. Use a new, empty 1GB disk."
    exit 1
fi
echo "Using $DISK"

# Hostnames
hostnamectl set-hostname node2.rhcsa.home
# Remove the lab lines added during setup, so they aren't listed twice
sed -i '/rhcsa\.home/d' /etc/hosts
cat >> /etc/hosts << 'HOSTS'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1 servera.rhcsa.home
192.168.70.20  node2.rhcsa.home node2
HOSTS

# Task 16: existing logical volume to resize
wipefs -a "$DISK"
pvcreate "$DISK"
vgcreate datavg "$DISK"
lvcreate -y -L 200M -n datalv datavg
mkfs.ext4 /dev/datavg/datalv
mkdir -p /data
echo "/dev/datavg/datalv  /data  ext4  defaults  0 0" >> /etc/fstab
systemctl daemon-reload
mount -a

# Task 21a (RHEL 9): container user, and allow the HTTP registry
useradd devops
echo "devops:flamingo" | chpasswd
mkdir -p /etc/containers/registries.conf.d
cat > /etc/containers/registries.conf.d/rhcsa.conf << 'REG'
[[registry]]
location = "repo.rhcsa.home:5000"
insecure = true
REG

# Turn off the node's own repos, like the real exam. Only the exam repos should work.
if command -v subscription-manager >/dev/null; then
    subscription-manager config --rhsm.manage_repos=0
fi
mkdir -p /root/repos-backup
mv /etc/yum.repos.d/*.repo /root/repos-backup/ 2>/dev/null || true
dnf clean all

# Save the grader now, while there is internet (node1 loses it in task 1)
curl -sf -o /root/grade-node2.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam/grade-node2.sh

echo "node2 ready for the mock exam"
