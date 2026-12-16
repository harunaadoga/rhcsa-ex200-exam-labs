#!/bin/bash
# Runs once on each VM when Vagrant first creates it. Same result as steps 2 and 3 of setup.md.
set -e
IP=$1
NAME=$2

# Lab network on the second network card. The first card is Vagrant's own.
DEV=$(nmcli -g DEVICE,TYPE device | awk -F: '$2=="ethernet" {print $1}' | sed -n 2p)
if [ -z "$DEV" ]; then
    echo "No second network card found."
    exit 1
fi
for uuid in $(nmcli -g UUID,DEVICE con show | awk -F: -v d="$DEV" '$2==d {print $1}'); do
    nmcli con delete "$uuid"
done
nmcli con add type ethernet con-name lab ifname "$DEV" \
    ipv4.method manual ipv4.addresses "$IP/24" ipv4.gateway 192.168.70.1 \
    ipv4.dns 1.1.1.1 ipv4.route-metric 200
nmcli con up lab

# Firewall and SELinux, like a normal RHEL install
dnf install -y firewalld
systemctl enable --now firewalld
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
useradd -G wheel hadoga
echo "hadoga:redhat" | chpasswd

# Lab hostnames (the repo server adds its own in setup-repo.sh)
if [ "$NAME" != "repo" ]; then
    cat >> /etc/hosts << 'EOF'
192.168.70.5   repo.rhcsa.home repo
192.168.70.10  node1.rhcsa.home node1
192.168.70.20  node2.rhcsa.home node2
EOF
fi

echo "$NAME ready on $IP"
