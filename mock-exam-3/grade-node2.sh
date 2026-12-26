#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 3 grader for node2 (tasks 18-22). Run as root on node2.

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

echo "Task 18: node2 doesn't boot"
check "root password flamingo"       "pw root flamingo"
check "Booted normally"              "systemctl is-active multi-user.target"
check "/archive is archivelv"        "[ \"\$(findmnt -no SOURCE /archive)\" = /dev/mapper/datavg-archivelv ]"
check "/archive in fstab"            "findmnt --fstab --evaluate -no SOURCE /archive | grep -Eq '^/dev/(mapper/datavg-archivelv|datavg/archivelv|dm-[0-9]+)\$'"
check "Data is still there"          "grep -q 'keep this file' /archive/important.txt"

echo "Task 19: Extend a full volume group"
LVMB=$(lvmb datavg/archivelv)
FSMB=$(tune2fs -l /dev/datavg/archivelv 2>/dev/null | awk '/^Block count:/ {c=$3} /^Block size:/ {s=$3} END {print int(c*s/1048576)}')
check "datavg has two disks"         "[ \"\$(vgs --noheadings -o pv_count datavg | tr -d ' ')\" = 2 ]"
check "archivelv is 1280-1320MB"     "between ${LVMB:-0} 1280 1320"
check "Filesystem extended too"      "between ${FSMB:-0} 1270 1320"

echo "Task 20: Swap and a new volume group"
NEW_SWAP=""
for dev in $(swapon --noheadings --show=NAME); do
    size=$(( $(blockdev --getsize64 "$dev") / 1048576 ))
    if between "$size" 290 310; then NEW_SWAP=$dev; fi
done
check "300MB swap active"            "[ -n \"$NEW_SWAP\" ]"
SWAPUUID=""
[ -n "$NEW_SWAP" ] && SWAPUUID=$(blkid -s UUID -o value "$NEW_SWAP")
check "Swap in fstab by UUID"        "[ -n \"$SWAPUUID\" ] && grep -Eq '^UUID=\"?$SWAPUUID\"?[[:space:]].*swap' /etc/fstab"
check "VG media PE size 32MB"        "vgs --noheadings --units m -o vg_extent_size media | grep -q '32.00m'"
check "LV videos has 20 extents"     "lvdisplay media/videos | grep -Eq 'Current LE +20\$'"
check "/mnt/videos is ext4"          "[ \"\$(findmnt -no FSTYPE /mnt/videos)\" = ext4 ]"
check "Mounted by label in fstab"    "[ \"\$(findmnt -no LABEL /mnt/videos)\" = VIDEOS ] && grep -Eq '^LABEL=\"?VIDEOS\"?[[:space:]]+/mnt/videos[[:space:]]' /etc/fstab"

echo "Task 21: Boot loader"
check "Timeout 10 seconds"           "grep -Eq '^GRUB_TIMEOUT=\"?10\"?\$' /etc/default/grub && grep -q 'set timeout=10\$' /boot/grub2/grub.cfg"

# Task 22 is graded for your OS version. To grade the other one: EXAM=9 bash /root/grade-node2.sh
MAJOR=${EXAM:-$(. /etc/os-release; echo "${VERSION_ID%%.*}")}
if [ "$MAJOR" -ge 10 ]; then
    echo "Task 22b: Flatpak (RHEL 10)"
    check "flatpak installed"        "rpm -q flatpak"
    check "Remote apps, system-wide" "flatpak remotes --system --columns=name | grep -qx apps"
    check "Calculator installed, system-wide" "flatpak list --system --app --columns=application | grep -qx org.gnome.Calculator"

    echo "Task 22c: Fix a systemd timer (RHEL 10)"
    prop() { systemctl show -p "$1" --value cleanup.timer; }
    # Run the service once and look for its message in the log
    START=$(date +%s)
    systemctl start cleanup.service 2>/dev/null
    sleep 2
    check "cleanup.service works"    "journalctl -q --since @$START | grep -v ' systemd\\[' | grep -q 'Cleanup done'"
    check "Timer runs cleanup.service" "[ \"\$(prop Unit)\" = cleanup.service ]"
    check "Timer set to Sunday 03:00" "[ \"\$(prop TimersCalendar | grep -c OnCalendar)\" = 1 ] && prop TimersCalendar | grep -qF 'OnCalendar=Sun *-*-* 03:00:00 ;'"
    check "Missed run happens at boot" "[ \"\$(prop Persistent)\" = yes ]"
    check "Timer active"             "systemctl is-active cleanup.timer"
    check "Timer enabled"            "systemctl is-enabled cleanup.timer"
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
