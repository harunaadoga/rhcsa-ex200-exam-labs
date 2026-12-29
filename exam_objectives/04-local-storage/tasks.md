# 04 - Configure Local Storage

> Your second disk may be `/dev/sdb` (VirtualBox, VMware, Proxmox, Vagrant) or `/dev/vdb` (KVM, UTM). Check with `lsblk` and use yours.

## In Plain Words
- A **physical volume (PV)** is a disk or partition you give to LVM.
- A **volume group (VG)** joins one or more PVs into one pool of space.
- A **logical volume (LV)** is a piece of that pool. You format it and mount it.
- **Extents** are the small blocks the pool is split into. 32 extents of 20MB is 640MB.
- **Mounting** connects a filesystem to a directory, so you can use it.
- **Swap** is disk space the system can use when memory runs low.
- `/etc/fstab` lists what to mount at every boot. That's what makes a mount persistent.

## Task 1: LVM Setup
Create a logical volume named `devops_lv` with 32 extents using /dev/vdb.

- Volume Group: `devops_vg` with 20MB physical extents
- Format as ext4
- Mount persistently at `/mnt/devops_lv`

## Task 2: Swap Volume
From /dev/vdb, create an 800MB swap partition and configure it to mount persistently.

All changes must survive reboot.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
