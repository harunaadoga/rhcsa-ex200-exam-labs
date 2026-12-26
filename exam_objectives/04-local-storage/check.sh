#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Checks lab 04 (Configure Local Storage). Run as root on node1, before you do lab 05.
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

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

echo "Task 1: LVM setup"
PE=$(vgs --noheadings --units m --nosuffix -o vg_extent_size devops_vg 2>/dev/null | cut -d. -f1 | tr -d ' ')
LE=$(lvdisplay devops_vg/devops_lv 2>/dev/null | awk '/Current LE/ {print $3}')
check "devops_vg has 20MB extents"   "[ \"$PE\" = 20 ]"
check "devops_lv has 32 extents"     "[ \"$LE\" = 32 ]"
check "devops_lv is ext4"            "[ \"\$(blkid -s TYPE -o value /dev/devops_vg/devops_lv)\" = ext4 ]"
check "Mounted at /mnt/devops_lv"    "[ -e /dev/devops_vg/devops_lv ] && [ \"\$(realpath \"\$(findmnt -n -o SOURCE /mnt/devops_lv)\")\" = \"\$(realpath /dev/devops_vg/devops_lv)\" ]"
check "/mnt/devops_lv in fstab"      "findmnt --fstab /mnt/devops_lv"

echo "Task 2: Swap"
SWAP=$(swapon --show=NAME,TYPE,SIZE --bytes --noheadings 2>/dev/null | awk '$2=="partition" && $3>=780*1048576 && $3<=820*1048576 {print $1; exit}')
in_fstab=no
for dev in $(findmnt --fstab --evaluate -n -t swap -o SOURCE 2>/dev/null); do
    [ -n "$SWAP" ] && [ "$(realpath "$dev")" = "$(realpath "$SWAP")" ] && in_fstab=yes
done
check "800MB swap is on"             "[ -n \"$SWAP\" ]"
check "800MB swap in fstab"          "[ $in_fstab = yes ]"

echo
echo "Score: $PASS passed, $FAIL failed"
