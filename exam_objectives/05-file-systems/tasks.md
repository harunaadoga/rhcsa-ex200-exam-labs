# 05 - Create & Configure File Systems

## In Plain Words
- A logical volume and its filesystem are two separate things. When you resize one, you must resize the other.
- Making a volume smaller can destroy data. ext4 can be made smaller, XFS can't.
- **NFS** shares a directory from one server to others over the network.
- **autofs** mounts a share only when someone opens it, and unmounts it when nobody is using it.
- Here, bobby's home directory is on the repo server. autofs brings it to node1 when he logs in.

## Task 1: Resize Logical Volume
Resize the existing `devops_lv` logical volume to 250MB (acceptable range 225–270MB) and resize the filesystem accordingly.

## Task 2: Autofs for Remote Home Directories
Needs the optional `repo` VM from the [setup guide](../../mock-exam/setup.md).

- Create user `bobby` (UID `2060`, no home dir, base dir `/mnt/netdir`, password `hoppy`)
- Configure NFS autofs so bobby's home mounts at `/mnt/netdir/bobby`
- NFS source: `repo.rhcsa.home:/home/bobby`

Test by logging in as bobby.

## Check your work
Reboot node1 first, so you know your setup survives it. The repo VM must be running. Then, as root on node1:

```bash
curl -o check-lab05.sh https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/exam_objectives/05-file-systems/check.sh
bash check-lab05.sh
```

Each line shows PASS or FAIL. Fix anything that failed and run it again.

> `Could not resolve host`? Your VM's DNS isn't set for the internet. Run `nmcli con show` to find your connection name, then run these with your own name instead of `enp1s0`:
> ```bash
> nmcli con mod "enp1s0" ipv4.dns 1.1.1.1
> nmcli con up "enp1s0"
> ```

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
