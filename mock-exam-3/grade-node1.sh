#!/bin/bash
# Copyright (C) 2025-2027 Haruna Adoga, GPL-3.0. https://github.com/harunaadoga/rhcsa-ex200-exam-labs
# Mock exam 3 grader for node1 (tasks 1-17). Run as root on node1.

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

echo "Task 1: Networking"
DEV=$(ip -4 -o addr show | awk '/ 192\.168\.70\.10\// {print $2; exit}')
CON=$(nmcli -g GENERAL.CONNECTION device show "$DEV" 2>/dev/null)
check "IP 192.168.70.10/24"          "ip -4 addr | grep -q 'inet 192.168.70.10/24'"
check "Starts by itself"             "[ \"\$(nmcli -g connection.autoconnect con show \"$CON\")\" = yes ]"
check "Gateway on 192.168.70.0/24"   "ip route | grep -q '^default via 192\.168\.70\.'"
check "DNS 192.168.70.5"             "grep -q '^nameserver 192.168.70.5' /etc/resolv.conf"
check "DNS search rhcsa.home"        "nmcli -g ipv4.dns-search con show \"$CON\" | grep -qw rhcsa.home"

echo "Task 2: Name resolution"
check "db.rhcsa.home is 192.168.70.20" "[ \"\$(getent ahostsv4 db.rhcsa.home | awk '{print \$1; exit}')\" = 192.168.70.20 ]"

echo "Task 3: Repositories"
check "BaseOS enabled"               "dnf -q repolist --enabled | grep -qi '^baseos'"
check "AppStream enabled"            "dnf -q repolist --enabled | grep -qi '^appstream'"
check "Repos work"                   "dnf -q makecache --refresh"

echo "Task 4: SELinux"
check "Enforcing now"                "[ \"\$(getenforce)\" = Enforcing ]"
check "Enforcing after a reboot"     "grep -q '^SELINUX=enforcing' /etc/selinux/config"

echo "Task 5: Password aging"
check "Maximum 90 days"              "grep -Eq '^PASS_MAX_DAYS[[:space:]]+90\$' /etc/login.defs"
check "Warning 14 days"              "grep -Eq '^PASS_WARN_AGE[[:space:]]+14\$' /etc/login.defs"

echo "Task 6: Users and groups"
check "ana has ops as extra group"   "id -nG ana | grep -qw ops && [ \"\$(id -gn ana)\" != ops ]"
check "ben has ops as primary group" "[ \"\$(id -gn ben)\" = ops ]"
check "Both got the new aging"       "[ \"\$(shadow ana 5):\$(shadow ana 6)\" = 90:14 ] && [ \"\$(shadow ben 5):\$(shadow ben 6)\" = 90:14 ]"
check "Both passwords are flamingo"  "pw ana flamingo && pw ben flamingo"

echo "Task 7: Fix a user"
check "carla has a Bash shell"       "getent passwd carla | grep -Eq ':(/usr)?/bin/bash\$'"
check "carla password flamingo"      "pw carla flamingo"
check "carla never expires"          "id carla && [ -z \"\$(shadow carla 8)\" ]"

echo "Task 8: Limited sudo"
check "ana can restart crond"        "sudo -l -U ana /usr/bin/systemctl restart crond"
check "ben can restart crond"        "sudo -l -U ben /usr/bin/systemctl restart crond"
check "Nothing else is allowed"      "sudo -l -U ana /usr/bin/systemctl restart crond && ! sudo -l -U ana /usr/bin/systemctl stop crond && ! sudo -l -U ana /usr/bin/id"

echo "Task 9: File permissions"
F=/srv/ops/plan.txt
check "ana can read and change it"   "runuser -u ana -- test -r $F && runuser -u ana -- test -w $F"
check "ben can read and change it"   "runuser -u ben -- test -r $F && runuser -u ben -- test -w $F"
check "Everyone else has no access"  "runuser -u ana -- test -r $F && [ \"\$(stat -c %a $F | tail -c 2)\" = 0 ] && ! runuser -u nobody -- test -r $F"
check "root owns the file"           "runuser -u ana -- test -r $F && [ \"\$(stat -c %U $F)\" = root ]"

echo "Task 10: Links"
check "Hard link"                    "[ ! -L /opt/report-hard ] && [ /opt/report.txt -ef /opt/report-hard ]"
check "Symbolic link"                "[ -L /opt/report-soft ] && [ /opt/report.txt -ef /opt/report-soft ]"

echo "Task 11: Shell script"
T=$(mktemp -d)
mkdir "$T/sub" "$T/empty"
touch "$T/a" "$T/b" "$T/sub/c"
check "Script is executable"         "[ -x /root/countfiles.sh ]"
check "Counts files in a directory"  "[ \"\$(/root/countfiles.sh $T)\" = '$T: 3 files' ]"
check "Takes more than one"          "/root/countfiles.sh $T $T/empty | grep -qx '$T/empty: 0 files'"
check "Not a directory"              "/root/countfiles.sh $T $T/a | grep -qx '$T/a: not a directory'"
check "Nothing given"                "/root/countfiles.sh 2>&1 | grep -q '^Usage:'"
rm -r "$T"

echo "Task 12: Runaway process"
check "Not running"                  "! pgrep -f /usr/local/bin/data-sync"
check "Doesn't start at boot"        "! systemctl is-enabled data-sync.service"

echo "Task 13: SSH on a second port"
check "sshd listens on 22 and 2222"  "ss -tlnH | grep -Eq '[:*]22 ' && ss -tlnH | grep -Eq '[:*]2222 '"
check "SELinux allows port 2222"     "semanage port -l | grep -E '^ssh_port_t' | grep -Eq '(^|[ ,])2222(,|\$)'"
check "Firewall open for both"       "(firewall-cmd --permanent --query-service=ssh || firewall-cmd --permanent --query-port=22/tcp) && firewall-cmd --permanent --query-port=2222/tcp"
check "sshd enabled"                 "systemctl is-enabled sshd"

echo "Task 14: Firewall"
check "http allowed"                 "firewall-cmd --permanent --query-service=http && firewall-cmd --query-service=http"
check "cockpit removed"              "firewall-cmd --state && ! firewall-cmd --permanent --query-service=cockpit && ! firewall-cmd --query-service=cockpit"

echo "Task 15: SELinux boolean"
check "Database connections allowed" "getsebool httpd_can_network_connect_db | grep -q 'on\$'"
check "Survives a reboot"            "semanage boolean -l | grep -E '^httpd_can_network_connect_db ' | grep -Eq '\(on *, *on\)'"
check "Nothing more than that"       "getsebool httpd_can_network_connect | grep -q 'off\$'"

echo "Task 16: One-time job"
JOB=$(atq 2>/dev/null | awk '/Jan +1 10:00:00 2030/ {print $1; exit}')
check "Job set for 10:00, 1 Jan 2030" "[ -n \"$JOB\" ]"
check "Runs the right command"       "at -c $JOB | grep -q 'logger.*Happy New Decade'"
check "atd enabled"                  "systemctl is-enabled atd"

echo "Task 17: Autofs"
check "bobby UID 2060"               "[ \"\$(id -u bobby)\" = 2060 ]"
check "bobby password flamingo"      "pw bobby flamingo"
check "bobby home /nethome/bobby"    "[ \"\$(getent passwd bobby | cut -d: -f6)\" = /nethome/bobby ]"
check "autofs enabled"               "systemctl is-enabled autofs"
check "Home mounts over NFS"         "runuser -u bobby -- ls /nethome/bobby && findmnt -n /nethome/bobby | grep -Eq '(repo.rhcsa.home|repo|192.168.70.5):/home/bobby'"

echo
echo "Score: $PASS passed, $FAIL failed"
