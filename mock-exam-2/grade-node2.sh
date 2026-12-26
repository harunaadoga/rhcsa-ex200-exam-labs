#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 2 grader for node2 (tasks 16-22). Run as root on node2.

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
# Size of a logical volume in MB
lvmb() { lvs --noheadings --units m --nosuffix -o lv_size "$1" 2>/dev/null | cut -d. -f1 | tr -d ' '; }

[ "$(id -u)" -eq 0 ] || { echo "Run as root"; exit 1; }

echo "Task 16: Root password"
check "root password flamingo"       "pw root flamingo"

echo "Task 17: Boot target"
check "Default is multi-user"        "[ \"\$(systemctl get-default)\" = multi-user.target ]"

echo "Task 18: Logical volume with XFS"
check "VG research PE size 8MB"      "vgs --noheadings --units m -o vg_extent_size research | grep -q '8.00m'"
check "LV results has 60 extents"    "lvdisplay research/results | grep -Eq 'Current LE +60\$'"
check "/mnt/results is xfs"          "[ \"\$(findmnt -no FSTYPE /mnt/results)\" = xfs ]"
UUID=$(blkid -s UUID -o value /dev/research/results 2>/dev/null)
check "Mounted by UUID in fstab"     "[ -n \"$UUID\" ] && grep -Eq '^UUID=\"?$UUID\"?[[:space:]]+/mnt/results[[:space:]]' /etc/fstab"

echo "Task 19: Swap on a logical volume"
SWAPMB=$(lvmb research/swaplv)
check "swaplv is 256MB"              "between ${SWAPMB:-0} 256 264"
check "swaplv is active swap"        "swapon --noheadings --show=NAME | xargs -r -n1 readlink -f | grep -qx \"\$(readlink -f /dev/research/swaplv)\""
SWAPUUID=$(blkid -s UUID -o value /dev/research/swaplv 2>/dev/null)
check "Swap in fstab"                "grep -Eq '^(/dev/research/swaplv|/dev/mapper/research-swaplv|UUID=\"?${SWAPUUID:-none}\"?)[[:space:]].*swap' /etc/fstab"

echo "Task 20: VFAT partition"
check "/mnt/usbdata is vfat"         "[ \"\$(findmnt -no FSTYPE /mnt/usbdata)\" = vfat ]"
check "Label is USBDATA"             "[ \"\$(findmnt -no LABEL /mnt/usbdata)\" = USBDATA ]"
VFATMB=$(( $(findmnt -bno SIZE /mnt/usbdata 2>/dev/null || echo 0) / 1048576 ))
check "Partition is about 300MB"     "between $VFATMB 280 320"
check "Mounted by label in fstab"    "grep -Eq '^LABEL=\"?USBDATA\"?[[:space:]]+/mnt/usbdata[[:space:]]' /etc/fstab"

echo "Task 21: Extend a logical volume"
LVMB=$(lvmb datavg/datalv)
check "datalv is 580-620MB"          "between ${LVMB:-0} 580 620"
FSMB=$(xfs_info /data 2>/dev/null | awk -F'[=, ]+' '/^data/ {for(i=1;i<=NF;i++){if($i=="bsize")b=$(i+1); if($i=="blocks")n=$(i+1)}} END {print int(b*n/1048576)}')
check "Filesystem extended too"      "between ${FSMB:-0} 570 620"
check "Data is still there"          "grep -q 'keep this file' /data/important.txt"

# Task 22 is graded for your OS version. To grade the other one: EXAM=9 bash /root/grade-node2.sh
MAJOR=${EXAM:-$(. /etc/os-release; echo "${VERSION_ID%%.*}")}
if [ "$MAJOR" -ge 10 ]; then
    echo "Task 22b: Flatpak for one user (RHEL 10)"
    check "flatpak installed"        "rpm -q flatpak"
    check "flathub remote for hadoga" "runuser -l hadoga -c 'flatpak remotes --user --columns=name' | grep -qx flathub"
    check "Firefox for hadoga"       "runuser -l hadoga -c 'flatpak list --user --app --columns=application' | grep -qx org.mozilla.firefox"
    check "Nothing is system-wide"   "rpm -q flatpak && ! flatpak remotes --system --columns=name | grep -qx flathub && ! flatpak list --system --app --columns=application | grep -qx org.mozilla.firefox"

    echo "Task 22c: Systemd timer (RHEL 10)"
    prop() { systemctl show -p "$1" --value health-check.timer; }
    # Run the service once and look for its message in the log
    START=$(date +%s)
    systemctl start health-check.service 2>/dev/null
    sleep 2
    check "Service logs the message" "journalctl -q --since @$START | grep -v ' systemd\\[' | grep -q 'Health check done'"
    check "Timer runs health-check.service" "[ \"\$(prop Unit)\" = health-check.service ]"
    check "Timer runs every 15 minutes" "prop TimersCalendar | grep -Eq 'OnCalendar=\*-\*-\* \*:00(/15|,15,30,45):00 ;'"
    check "Timer active"             "systemctl is-active health-check.timer"
    check "Timer enabled"            "systemctl is-enabled health-check.timer"
else
    echo "Task 22a: Containers (RHEL 9)"
    HARUNA_UID=$(id -u haruna)
    # Run from / so podman doesn't fail on root's home directory
    podman_haruna() {
        (cd / && runuser -u haruna -- env XDG_RUNTIME_DIR=/run/user/$HARUNA_UID podman "$@")
    }
    check "Image web_image exists"   "podman_haruna image exists web_image"
    check "haruna_web running"       "podman_haruna ps --format '{{.Names}}' | grep -qx haruna_web"
    check "Uses web_image"           "podman_haruna inspect haruna_web --format '{{.ImageName}}' | grep -q web_image"
    check "Port 8000 works"          "curl -s http://localhost:8000 | grep -q 'RHCSA container works'"
    check "/opt/user_files -> /opt/userfiles" "podman_haruna inspect haruna_web --format '{{range .Mounts}}{{.Source}}:{{.Destination}} {{end}}' | grep -q '/opt/user_files:/opt/userfiles'"
    check "Service enabled"          "ls /home/haruna/.config/systemd/user/default.target.wants/container-haruna_web.service"
    check "Linger enabled for haruna" "loginctl show-user haruna -p Linger | grep -q yes"
fi

echo
echo "Score: $PASS passed, $FAIL failed"
