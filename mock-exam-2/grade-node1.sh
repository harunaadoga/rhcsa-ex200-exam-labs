#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 2 grader for node1 (tasks 1-15). Run as root on node1. node2 must be running for task 14.

PASS=0
FAIL=0
check() {
    if eval "$2" >/dev/null 2>&1; then
        echo "  PASS  $1"; PASS=$((PASS+1))
    else
        echo "  FAIL  $1"; FAIL=$((FAIL+1))
    fi
}
pw() {
    hash=$(awk -F: -v u="$1" '$1==u {print $2}' /etc/shadow)
    python3 -c 'import ctypes,ctypes.util,sys; l=ctypes.CDLL(ctypes.util.find_library("crypt")); l.crypt.restype=ctypes.c_char_p; r=l.crypt(sys.argv[1].encode(),sys.argv[2].encode()); sys.exit(0 if r and r.decode()==sys.argv[2] else 1)' "$2" "$hash"
}
# Field of a user's line in /etc/shadow
shadow() { awk -F: -v u="$1" -v f="$2" '$1==u {print $f}' /etc/shadow; }

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

echo "Task 1: Networking and hostname"
DEV=$(ip -4 -o addr show | awk '/ 192\.168\.70\.10\// {print $2; exit}')
CON=$(nmcli -g GENERAL.CONNECTION device show "$DEV" 2>/dev/null)
check "IPv4 192.168.70.10/24"        "ip -4 addr | grep -q 'inet 192.168.70.10/24'"
check "Old address is gone"          "! ip -4 addr | grep -q 'inet 10.0.0.10/'"
check "Gateway on 192.168.70.0/24"   "ip route | grep -q '^default via 192\.168\.70\.'"
check "DNS 192.168.70.5"             "grep -q '^nameserver 192.168.70.5' /etc/resolv.conf"
check "DNS search rhcsa.home"        "nmcli -g ipv4.dns-search con show \"$CON\" | grep -qw rhcsa.home"
check "Hostname alpha.rhcsa.home"    "[ \"\$(hostnamectl hostname)\" = alpha.rhcsa.home ]"

echo "Task 2: Software"
check "BaseOS repo configured"       "grep -rq 'repo.rhcsa.home/repo/BaseOS' /etc/yum.repos.d/"
check "AppStream repo configured"    "grep -rq 'repo.rhcsa.home/repo/AppStream' /etc/yum.repos.d/"
check "Repos work"                   "grep -rq repo.rhcsa.home/repo/BaseOS /etc/yum.repos.d/ && dnf -q makecache"
check "zip installed"                "rpm -q zip"
check "tree removed"                 "! rpm -q tree"

echo "Task 3: Users and groups"
check "developers has GID 5000"      "[ \"\$(getent group developers | cut -d: -f3)\" = 5000 ]"
check "maya in developers"           "id -nG maya | grep -qw developers && [ \"\$(id -gn maya)\" != developers ]"
check "noah in developers"           "id -nG noah | grep -qw developers && [ \"\$(id -gn noah)\" != developers ]"
check "sofia UID 4100"               "[ \"\$(id -u sofia)\" = 4100 ]"
check "sofia not in developers"      "id sofia && ! id -nG sofia | grep -qw developers"
check "sofia expires 31 Dec 2030"    "[ \"\$(shadow sofia 8)\" = $(( $(date -ud 2030-12-31 +%s) / 86400 )) ]"
check "All passwords are flamingo"   "pw maya flamingo && pw noah flamingo && pw sofia flamingo"

echo "Task 4: Password aging"
check "maya maximum 60 days"         "[ \"\$(shadow maya 5)\" = 60 ]"
check "maya warning 10 days"         "[ \"\$(shadow maya 6)\" = 10 ]"

echo "Task 5: Sudo"
check "maya can use sudo without a password" "runuser -u maya -- sudo -n true"
check "noah can use sudo without a password" "runuser -u noah -- sudo -n true"
check "The rule is for the group"    "grep -rhq '^[[:space:]]*%developers' /etc/sudoers /etc/sudoers.d/"

echo "Task 6: Default permissions"
check "noah's umask is 027"          "[ \"\$(runuser -l noah -c umask)\" = 0027 ]"

echo "Task 7: Find files"
check "/root/bigfiles.txt correct"   "[ -s /root/bigfiles.txt ] && diff <(find /opt/projects -type f -size +5M | sort) <(sort /root/bigfiles.txt)"

echo "Task 8: Search text"
check "/root/under.txt correct"      "[ -s /root/under.txt ] && diff <(grep '^under.*ing\$' /usr/share/dict/words) /root/under.txt"

echo "Task 9: Archive"
check "Archive is bzip2"             "bzip2 -t /root/etc_backup.tar.bz2"
check "Archive contains /etc"        "tar -tjf /root/etc_backup.tar.bz2 | grep -Eq '^(\./|/)?etc/fstab\$'"

echo "Task 10: Shell script"
check "Script is executable"         "[ -x /root/usercheck.sh ]"
check "Existing user"                "[ \"\$(/root/usercheck.sh root)\" = 'root has UID 0' ]"
check "Missing user"                 "[ \"\$(/root/usercheck.sh nosuchuser)\" = 'nosuchuser not found' ]"
check "No username"                  "/root/usercheck.sh 2>&1 | grep -q '^Usage:'"

echo "Task 11: Cron job"
check "noah cron 18:30 Mon-Fri"      "crontab -l -u noah | grep -Eiq '^30[[:space:]]+18[[:space:]]+\*[[:space:]]+\*[[:space:]]+(1-5|mon-fri)[[:space:]].*logger.*Daily check'"

echo "Task 12: System journal"
check "Journal saved to disk"        "ls /var/log/journal/*/system.journal"

echo "Task 13: Web server"
check "SELinux enforcing"            "[ \"\$(getenforce)\" = Enforcing ]"
check "httpd enabled"                "systemctl is-enabled httpd"
check "httpd running"                "systemctl is-active httpd"
check "Firewall open"                "firewall-cmd --permanent --query-service=http || firewall-cmd --permanent --query-port=80/tcp"
check "Website works"                "curl -s http://192.168.70.10/ | grep -q 'exam two works'"
check "SELinux context restored"    "stat -c %C /var/www/site/index.html | grep -q httpd_sys_content_t"

echo "Task 14: SSH keys and copying files"
check "maya logs in with a key"      "runuser -l maya -c 'ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new hadoga@192.168.70.20 true'"
check "hosts.node1 is on node2"      "runuser -l maya -c 'ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new hadoga@192.168.70.20 cat hosts.node1' | grep -q alpha.rhcsa.home"

echo "Task 15: NFS"
check "NFS share mounted"            "findmnt -no SOURCE /mnt/projects | grep -Eq '^(repo.rhcsa.home|repo|192.168.70.5):/home/netuser1'"
check "Mounted read-only"            "findmnt -no OPTIONS /mnt/projects | grep -Eq '(^|,)ro(,|\$)'"
check "Mount in fstab"               "findmnt --fstab /mnt/projects"

echo
echo "Score: $PASS passed, $FAIL failed"
