#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Runs once on each VM when Vagrant first creates it. Same result as steps 2 and 3 of setup.md.
set -e
IP=$1
NAME=$2

# The repo server needs the DVD and room to copy it. Check before changing anything.
if [ "$NAME" = "repo" ]; then
    if ! blkid /dev/sr0 > /dev/null 2>&1; then
        echo "ERROR: no DVD in the repo VM. Run: vagrant destroy -f repo, then ISO=/path/to/your.iso vagrant up"
        exit 1
    fi
    FREE=$(df --output=avail -BG / | tail -1 | tr -dc '0-9')
    if [ "$FREE" -lt 12 ]; then
        echo "ERROR: the repo VM has ${FREE}GB free on /. It needs at least 12GB to copy the DVD."
        exit 1
    fi
fi

# Lab network on the second network card. The first card is Vagrant's own,
# the one with the default route.
NAT=$(ip -4 route show default | awk '{print $5; exit}')
DEV=$(nmcli -g DEVICE,TYPE device | awk -F: -v n="$NAT" '$2=="ethernet" && $1!=n {print $1; exit}')
if [ -z "$DEV" ]; then
    echo "ERROR: no second network card found."
    exit 1
fi
for uuid in $(nmcli -g UUID,DEVICE con show | awk -F: -v d="$DEV" '$2==d {print $1}'); do
    nmcli con delete "$uuid"
done
nmcli con add type ethernet con-name lab ifname "$DEV" \
    ipv4.method manual ipv4.addresses "$IP/24" ipv4.gateway 192.168.70.1 \
    ipv4.dns 1.1.1.1 ipv4.route-metric 200
nmcli con up lab

# Tools a normal RHEL install has but the Vagrant box leaves out:
# firewalld, LVM (pvcreate etc.), bzip2 and ACLs (setfacl)
dnf install -y firewalld lvm2 bzip2 acl
systemctl enable --now firewalld

# SELinux, like a normal RHEL install
if [ "$(getenforce)" != "Enforcing" ]; then
    echo "WARNING: SELinux is $(getenforce), not Enforcing. Several exam tasks need it enforcing."
fi

# A boot menu you can see and stop on the VM window (mock exam task 15).
# Cloud images hide it and send the console to a serial port, so undo both.
if grep -q '^GRUB_TIMEOUT=' /etc/default/grub; then
    sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=5/' /etc/default/grub
else
    echo 'GRUB_TIMEOUT=5' >> /etc/default/grub
fi
sed -i 's/console=ttyS[^ "]*//g; s/^GRUB_TERMINAL.*/GRUB_TERMINAL="console"/' /etc/default/grub
for arg in $(tr ' ' '\n' < /proc/cmdline | grep '^console=ttyS'); do
    grubby --update-kernel=ALL --remove-args="$arg"
done
grub2-editenv - unset menu_auto_hide
grub2-mkconfig -o /boot/grub2/grub.cfg

# Passwords: root and hadoga are both "redhat". Change them if you like.
echo "root:redhat" | chpasswd
id hadoga > /dev/null 2>&1 || useradd -G wheel hadoga
echo "hadoga:redhat" | chpasswd

# Lab hostnames (the repo server adds its own in setup-repo.sh)
if [ "$NAME" != "repo" ] && ! grep -q "repo.rhcsa.home" /etc/hosts; then
    cat >> /etc/hosts << 'EOF'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1
192.168.70.20  node2.rhcsa.home node2
EOF
fi

echo "$NAME ready on $IP"
