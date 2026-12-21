# 05 - Create & Configure File Systems

## Task 1: Resize Logical Volume
Uses the `devops_lv` volume from [lab 04](../04-local-storage/tasks.md).

Resize the existing `devops_lv` logical volume to 250MB (acceptable range 225–270MB) and resize the filesystem accordingly.

## Task 2: Autofs for Remote Home Directories
Needs the optional `repo` VM from the [setup guide](../../mock-exam/setup.md).

- Create user `bobby` (UID `2060`, no home dir, base dir `/mnt/netdir`, password `hoppy`)
- Configure NFS autofs so bobby's home mounts at `/mnt/netdir/bobby`
- NFS source: `repo.rhcsa.home:/home/bobby`

Test by logging in as bobby.

## Check your work
Reboot node1 first, so you know your setup survives it. Then, as root on node1:

```bash
curl -fsSLO https://raw.githubusercontent.com/harunaadoga/rhcsa-ex200-exam-labs/main/exam_objectives/05-file-systems/check.sh
bash check.sh
```

Each line shows PASS or FAIL. Fix anything that failed and run it again. The repo VM must be running for Task 2.
