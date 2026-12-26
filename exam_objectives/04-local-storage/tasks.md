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

## Check your work
Do this before lab 05, because lab 05 changes the size of `devops_lv`. Reboot node1 first, so you know your setup survives it. Then, as root on node1:

```bash
curl -o check-lab04.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/exam_objectives/04-local-storage/check.sh
bash check-lab04.sh
```

Each line shows PASS or FAIL. Fix anything that failed and run it again.

> `Could not resolve host`? Your VM's DNS isn't set for the internet. Run `nmcli con show` to find your connection name, then run these with your own name instead of `enp1s0`:
> ```bash
> nmcli con mod "enp1s0" ipv4.dns 1.1.1.1
> nmcli con up "enp1s0"
> ```

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
