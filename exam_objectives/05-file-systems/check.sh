#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Checks lab 05 (Create & Configure File Systems). Run as root on node1.
# It only reads your setup. It doesn't change anything.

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
between() {
    [ "$1" -ge "$2" ] && [ "$1" -le "$3" ]
}

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

echo "Task 1: Resize logical volume"
LV_MB=$(lvs --noheadings --units m --nosuffix -o lv_size devops_vg/devops_lv 2>/dev/null | cut -d. -f1 | tr -d ' ')
FS_MB=$(tune2fs -l /dev/devops_vg/devops_lv 2>/dev/null | awk '/^Block count:/ {c=$3} /^Block size:/ {s=$3} END {print int(c*s/1048576)}')
check "devops_lv is 225-270MB"      "between ${LV_MB:-0} 225 270"
check "Filesystem resized too"      "between ${FS_MB:-0} 225 270"
check "/mnt/devops_lv is mounted"   "findmnt /mnt/devops_lv"
check "/mnt/devops_lv in fstab"     "findmnt --fstab /mnt/devops_lv"

echo "Task 2: Autofs"
check "bobby has UID 2060"          "[ \"\$(id -u bobby)\" = 2060 ]"
check "Home is /mnt/netdir/bobby"   "[ \"\$(getent passwd bobby | cut -d: -f6)\" = /mnt/netdir/bobby ]"
check "Password is hoppy"           "pw bobby hoppy"
check "autofs running"              "systemctl is-active autofs"
check "autofs enabled"              "systemctl is-enabled autofs"
if timeout 5 bash -c '</dev/tcp/repo.rhcsa.home/2049' 2>/dev/null; then
    check "Home mounts over NFS"    "timeout 30 runuser -u bobby -- ls /mnt/netdir/bobby && findmnt -n /mnt/netdir/bobby | grep -Eq '(repo.rhcsa.home|192.168.70.5):/home/bobby'"
    check "bobby can write to it"   "timeout 30 runuser -u bobby -- test -w /mnt/netdir/bobby"
else
    check "repo.rhcsa.home is reachable (start the repo VM, then run this again)" "false"
fi

echo
echo "Score: $PASS passed, $FAIL failed"
