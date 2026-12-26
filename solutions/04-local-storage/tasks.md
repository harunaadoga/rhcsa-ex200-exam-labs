# Solutions - 04 Configure Local Storage

> Run as root on node1. /dev/vdb must be empty: `mklabel` wipes the partition table. On VirtualBox, VMware, Proxmox or Vagrant the disk is `/dev/sdb`: use that instead.

## Partition /dev/vdb

```bash
lsblk /dev/vdb

parted /dev/vdb mklabel gpt
parted /dev/vdb mkpart lvm 1MiB 1025MiB
parted /dev/vdb set 1 lvm on
parted /dev/vdb mkpart swap linux-swap 1025MiB 1825MiB
udevadm settle

# Verify
lsblk /dev/vdb              # vdb1 = 1G, vdb2 = 800M
```

## Task 1: LVM Setup

20MB x 32 = 640MB, so the LV is 640MB.
> Not sure of the maths? Bash can do it: `echo $((20*32))` prints `640`.

```bash
pvcreate /dev/vdb1
vgcreate -s 20M devops_vg /dev/vdb1
lvcreate -l 32 -n devops_lv devops_vg
mkfs.ext4 /dev/devops_vg/devops_lv
mkdir -p /mnt/devops_lv
```

```bash
vi /etc/fstab
```
Add this line at the end, then save and quit:
```
/dev/devops_vg/devops_lv  /mnt/devops_lv  ext4  defaults  0 0
```

```bash
systemctl daemon-reload
mount -a

# Verify
vgdisplay devops_vg | grep "PE Size"     # 20.00 MiB
lvdisplay devops_vg/devops_lv | grep "Current LE"   # 32
lvs                                       # 640.00m
df -h /mnt/devops_lv
```

## Task 2: Swap Partition

```bash
mkswap /dev/vdb2
blkid -s UUID -o value /dev/vdb2        # copy this UUID
vi /etc/fstab
```
Add this line at the end with your UUID, then save and quit:
```
UUID=<your-uuid>  swap  swap  defaults  0 0
```
> Use the UUID, not `/dev/vdb2`. Disk names can change between boots, and then a device name in fstab points at the wrong partition, or at nothing.

```bash
systemctl daemon-reload
swapon -a

# Verify
swapon                      # /dev/vdb2 800M
free -h
```

## Final Check

```bash
reboot
df -h /mnt/devops_lv
swapon --show
```

**Done?** [Check your work](../../exam_objectives/04-local-storage/tasks.md#check-your-work) with a script that shows PASS or FAIL for each part.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
