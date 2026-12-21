# Vagrant RHCSA Lab

Builds the whole lab with one command: the repo server, node1 and node2, on VirtualBox. It does steps 1 to 4 of [setup.md](../mock-exam/setup.md) for you.

Tested with VirtualBox 7.2.6 and Vagrant 2.4.9 on Ubuntu 26.04, with the AlmaLinux 10.3 DVD.

## What You Need

- [VirtualBox](https://www.virtualbox.org/wiki/Downloads) and [Vagrant](https://developer.hashicorp.com/vagrant/install)
- An x86_64 computer (Intel or AMD). Not Apple Silicon Macs: use [setup.md](../mock-exam/setup.md) with UTM instead
- About 6GB of free RAM and 40GB of free disk
- The **AlmaLinux 10 DVD ISO** (x86_64), from [almalinux.org](https://almalinux.org/get-almalinux). The VMs run AlmaLinux 10, and the repo server copies its packages from this ISO, so it must be AlmaLinux too

AlmaLinux 10 is rebuilt from the same source as RHEL 10, so the commands and exam tasks are the same. There's no public RHEL 10 Vagrant box. To practise on RHEL itself, use [setup.md](../mock-exam/setup.md).

## Build the Lab

```bash
git clone https://github.com/harunaadoga/rhcsa-ex200-exam-labs
cd rhcsa-ex200-exam-labs/vagrant
ISO=~/Downloads/AlmaLinux-10.3-x86_64-dvd.iso vagrant up
```

Use the path and name of your own ISO. The first run takes 20 to 40 minutes: the repo server copies the packages from the DVD. While each VM boots, a few `Warning: Connection reset. Retrying...` lines are normal. It ends with `node2 ready on 192.168.70.20`.

Setup can install a newer kernel. Reboot all three so they start on it:

```bash
for v in repo node1 node2; do vagrant ssh $v -c "sudo systemctl reboot"; done
```

Wait a minute, then check that all three are `running`:

```bash
vagrant status
```

Check that both nodes can reach the repo server:

```bash
vagrant ssh node1 -c "curl -sI http://repo.rhcsa.home/repo/BaseOS/ | head -1"     # HTTP/1.1 200 OK
vagrant ssh node2 -c "curl -sI http://repo.rhcsa.home/repo/BaseOS/ | head -1"     # HTTP/1.1 200 OK
```

Then save a snapshot of all three VMs:

```bash
vagrant snapshot save clean
```

### On Windows

Use **PowerShell**, not Command Prompt. Two commands are different. Everything else in this guide is the same.

Build the lab (use the path of your own ISO):

```powershell
git clone https://github.com/harunaadoga/rhcsa-ex200-exam-labs
cd rhcsa-ex200-exam-labs\vagrant
$env:ISO = "$HOME\Downloads\AlmaLinux-10.3-x86_64-dvd.iso"
vagrant up
```

Reboot all three:

```powershell
foreach ($v in "repo", "node1", "node2") { vagrant ssh $v -c "sudo systemctl reboot" }
```

The Vagrant RHCSA lab has not been tested on Windows yet. If something fails, please [open an issue](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/issues).

| VM | IP | Extra disks |
|----|----|-------------|
| repo | 192.168.70.5 | none |
| node1 | 192.168.70.10 | one 2GB disk |
| node2 | 192.168.70.20 | one 2GB disk and one 1GB disk |

The root and `hadoga` passwords are both `redhat`.

Each VM has two network cards. The first is Vagrant's own, for `vagrant ssh`. The second is on the lab network. Leave the first one alone.

Your computer can't reach the lab network (192.168.70.x) directly, so `ssh root@192.168.70.10` won't work from it. Use `vagrant ssh node1` and then `sudo -i`. Inside the lab, the VMs reach each other on 192.168.70.x as normal.

## The Objective Labs

```bash
vagrant ssh node1
sudo -i
```

Broke something? Go back to the snapshot:

```bash
vagrant snapshot restore --no-provision clean
```

## The Mock Exam

Go back to the clean snapshot, then run the prep scripts:

```bash
vagrant snapshot restore --no-provision clean
vagrant ssh node2 -c "curl -sO https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam/prep-node2.sh && sudo bash prep-node2.sh"
vagrant ssh node1 -c "curl -sO https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam/prep-node1.sh && sudo bash prep-node1.sh"
```

Then open the [exam](../mock-exam/exam.md) and start a 3 hour timer. Do the exam on the VM consoles, like the real exam: open VirtualBox, select `rhcsa-node1` or `rhcsa-node2`, and click **Show**. Click inside the window to type in it. Press the right `Ctrl` key to get your mouse back.

Four things are different from the [setup guide](../mock-exam/setup.md) lab:

- **Task 1:** node1 has two network connections. Fix the one called `lab`. The other one belongs to Vagrant: leave it alone, or `vagrant ssh` stops working. `vagrant ssh` works even before task 1, because it uses Vagrant's own network card. To practise it like the exam, do task 1 on the console. After that, you can work from `vagrant ssh node1` and `sudo -i`. Use the console for task 15.
- **Task 1:** node1 has two network connections. Fix the one called `lab`. The other one belongs to Vagrant: leave it alone, or `vagrant ssh` stops working. Once task 1 is done, you can work from `vagrant ssh node1` and `sudo -i` instead of the console. Use the console for task 15.
- **Rebooting:** reboot from inside the VM (`reboot`), never with `vagrant reload` or `vagrant halt` and `vagrant up`. Vagrant sets the hostname back to `node1.rhcsa.home` when it starts a VM, which would undo task 2.
- **Internet:** the nodes keep internet through Vagrant's network card during the exam. That doesn't change any task or the grading.
- **Root password:** node1's root password is `redhat`.

When you finish, grade on each node's console as root:

```bash
bash /root/grade-node1.sh        # on node1
bash /root/grade-node2.sh        # on node2
```

## Stop and Delete

```bash
vagrant halt                     # shut down all three VMs
vagrant destroy -f               # delete them (your ISO is not touched)
```

## If Something Goes Wrong

- **`vagrant up` says your VirtualBox version isn't supported:** install the latest Vagrant from [HashiCorp](https://developer.hashicorp.com/vagrant/install). Some Linux distributions ship an older one.
- **VirtualBox says VT-x or AMD-V is in use (Linux):** KVM has the CPU. Close other VMs, then run `sudo modprobe -r kvm_intel` (Intel) or `sudo modprobe -r kvm_amd` (AMD), and try again.
- **Windows: the VMs are very slow, or `vagrant up` times out while waiting for the machine to boot:** Hyper-V is on (WSL 2, Docker Desktop and Memory integrity use it), and VirtualBox runs much slower alongside it. Turn off Hyper-V, or use the [setup guide](../mock-exam/setup.md) with another hypervisor.
- **The repo VM stops with `no DVD`:** you ran `vagrant up` without `ISO=`. Run `vagrant destroy -f repo`, then the `ISO=... vagrant up` command again.
- **Anything else in the first build:** run `vagrant destroy -f`, then the `ISO=... vagrant up` command again. If it fails again, [open an issue](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/issues) with the last 30 lines of output.
