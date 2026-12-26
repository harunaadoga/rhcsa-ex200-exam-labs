# 04 - Configure Local Storage

> Your second disk may be `/dev/sdb` (VirtualBox, VMware, Proxmox, Vagrant) or `/dev/vdb` (KVM, UTM). Check with `lsblk` and use yours.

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
