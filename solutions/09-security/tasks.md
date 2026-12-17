# Solutions - 09 Manage Security

## Key-based Authentication (node1 to node2)

### Allow root SSH login (on node2)
RHEL, Rocky and AlmaLinux 9 and 10 block root password login by default, so `ssh-copy-id` as root fails until this is changed.
```bash
grep -r PermitRootLogin /etc/ssh/sshd_config /etc/ssh/sshd_config.d/
```
Set it in the first file that has it, or in sshd_config if no drop-in file has it:
```bash
vi /etc/ssh/sshd_config
```
Set this line, removing the `#` if it has one, then save and quit:
```
PermitRootLogin yes
```
```bash
systemctl restart sshd

# Verify
sshd -T | grep -i permitrootlogin      # permitrootlogin yes
```

### Generate key and copy it (on node1)
```bash
ssh-keygen                  # press Enter for all prompts
ssh-copy-id root@node2      # enter node2 root password once

# Verify
ssh root@node2              # logs in with no password prompt
```

## HTTPD + SELinux (node1)

Set the port, try to start httpd, read the error, fix it.

### Set the port
```bash
dnf install -y httpd policycoreutils-python-utils
vi /etc/httpd/conf/httpd.conf
```
Change the `Listen 80` line to this, then save and quit:
```
Listen 85
```
```bash
systemctl start httpd                   # fails
journalctl -u httpd --no-pager -n 20    # Permission denied ... make_sock ... :85
```
SELinux only lets httpd use the ports in `http_port_t`, and 85 isn't one of them.

### Allow port 85 in SELinux
```bash
semanage port -l | grep http_port_t     # 85 is not in the list
semanage port -a -t http_port_t -p tcp 85
semanage port -l | grep http_port_t     # 85 is in the list
```
> Forgot the syntax? `man semanage-port` has it under EXAMPLES.

### Start httpd
```bash
systemctl enable --now httpd
systemctl status httpd                  # active (running)
```

### Check the /var/www/html context
```bash
ls -Zd /var/www/html                    # httpd_sys_content_t
restorecon -Rv /var/www/html            # fixes it if it's wrong
echo "RHCSA works" > /var/www/html/index.html
```

### Open the firewall and test
```bash
firewall-cmd --permanent --add-port=85/tcp
firewall-cmd --reload

curl http://192.168.70.10:85             # RHCSA works
```

## Extra practice (no video)

## Task 3: SSH on Another Port (node1)

### 3.1 Listen on port 2222
```bash
vi /etc/ssh/sshd_config
```
Find the `#Port 22` line. Replace it with these two lines, then save and quit:
```
Port 22
Port 2222
```
> Keep `Port 22`. With only `Port 2222`, sshd stops listening on port 22 when it restarts, and your SSH session on port 22 won't reconnect.

### 3.2 SELinux and the firewall
SELinux only lets sshd use the ports labelled `ssh_port_t`.
```bash
dnf install -y policycoreutils-python-utils      # only if semanage is missing
semanage port -l | grep -w ssh_port_t            # ssh_port_t  tcp  22
semanage port -a -t ssh_port_t -p tcp 2222
semanage port -l | grep -w ssh_port_t            # ssh_port_t  tcp  2222, 22
```
If `semanage port -a` says the port is already defined, it belongs to another label. Use `-m` instead of `-a` to change it.
```bash
firewall-cmd --permanent --add-port=2222/tcp
firewall-cmd --reload

sshd -t                                          # no output means the config is valid
systemctl restart sshd

# Verify
ss -tlnp | grep sshd                             # listening on 22 and 2222
```

### 3.3 Test from node2
```bash
ssh -p 2222 hadoga@node1
```
