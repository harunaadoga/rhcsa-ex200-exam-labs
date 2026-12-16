# Vagrant Lab

Builds the whole lab with one command: the repo server, node1 and node2, on VirtualBox. It does steps 1 to 4 of [setup.md](../mock-exam/setup.md) for you.

## What You Need

- [VirtualBox](https://www.virtualbox.org/wiki/Downloads) and [Vagrant](https://developer.hashicorp.com/vagrant/install)
- An x86_64 computer (Intel or AMD). Not Apple Silicon Macs: use [setup.md](../mock-exam/setup.md) with UTM instead
- About 6 GB of free RAM and 40 GB of free disk
- The **AlmaLinux 10 DVD ISO** (x86_64), from [almalinux.org](https://almalinux.org/get-almalinux). The VMs run AlmaLinux 10, and the repo server copies its packages from this ISO, so it must be AlmaLinux too

AlmaLinux 10 is rebuilt from the same source as RHEL 10, so the commands and exam tasks are the same. There's no public RHEL 10 Vagrant box. To practise on RHEL itself, build the VMs by hand with [setup.md](../mock-exam/setup.md).

## Build the Lab

```bash
git clone https://github.com/harunaadoga/rhcsa-ex200-exam-labs
cd rhcsa-ex200-exam-labs/vagrant
ISO=~/Downloads/AlmaLinux-10.2-x86_64-dvd.iso vagrant up
```

Use the path and name of your own ISO. The first run takes a while: the repo server copies the packages from the DVD. It ends with `repo server ready`.

Then save a snapshot of all three VMs:

```bash
vagrant snapshot save clean
```

| VM | IP | Extra disks |
|----|----|-------------|
| repo | 192.168.70.5 | none |
| node1 | 192.168.70.10 | one 2GB disk |
| node2 | 192.168.70.20 | one 2GB disk and one 1GB disk |

The root and `hadoga` passwords are both `redhat`.

Each VM has two network cards. The first is Vagrant's own, for `vagrant ssh`. The second is on the lab network. Leave the first one alone.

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
vagrant ssh node1 -c "curl -sO https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam/prep-node1.sh && sudo bash prep-node1.sh"
vagrant ssh node2 -c "curl -sO https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/mock-exam/prep-node2.sh && sudo bash prep-node2.sh"
```

Then open the [exam](../mock-exam/exam.md) and start a 3 hour timer. Do the exam on the VM consoles, like the real exam: open VirtualBox, select `rhcsa-node1` or `rhcsa-node2`, and click **Show**. Click inside the window to type in it. Press the right `Ctrl` key to get your mouse back.

Four things are different from a lab you built by hand:

- **Task 1:** node1 has two network connections. Fix the one called `lab`. The other one belongs to Vagrant: leave it alone, or `vagrant ssh` stops working.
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
