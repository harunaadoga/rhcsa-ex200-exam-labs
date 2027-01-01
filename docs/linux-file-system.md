# The Linux File System

**On Windows, each drive has its own folders. On Linux, there is one tree, and drives are attached to it.** Linux calls folders **directories**.

```
/                    the root directory, where everything starts
├── home             each user's own files
│   └── haruna
├── root             the root user's home
├── etc              settings
├── usr
│   ├── bin          programs, like ls and cp
│   ├── sbin         programs for the administrator
│   └── local        software you add by hand
├── var              data that changes while the system runs
│   └── log          logs
├── opt              extra software, often from other companies
├── tmp              temporary files
├── boot             what Linux needs to start
├── dev              your hardware, shown as files
├── proc             live information about the system
└── mnt              a place to attach a disk
```

You'll see a few more on your own system. These are the ones to know first.

- `/usr` isn't for your own files. Yours are in `/home`.
- On the distros here, `/bin` is a link to `/usr/bin`, so they're the same place.

## If You Know Windows

| Windows | Linux |
|---|---|
| `C:\` | `/` |
| `C:\Users\haruna` | `/home/haruna` |
| `C:\Program Files` | Mostly `/usr/bin`, but an app's files are spread out |
| The registry | Mostly text files in `/etc` |
| `D:\` | Any directory you choose, like `/mnt/data` |
| `\` between names | `/` between names |

## Reading a Path

- `/etc/hostname` starts with `/`, so it means the same file wherever you are. That's an **absolute path**.
- The first `/` is the root directory. Every `/` after it only separates the names.
- `notes.txt` starts from the directory you're in. That's a **relative path**.
- `.` is this directory, `..` is one level up, and `~` is your home.

## What Is Mounting?

**Mounting** attaches a disk to a directory. Attach one to `/mnt/data`, and what you save there goes on that disk. `lsblk` shows your disks, and `df -h` shows where they're attached.

On a desktop, a USB drive is usually attached for you, under `/media` on Ubuntu or `/run/media` on Fedora and RHEL.

## Three Things Called Root

- `/` is the root directory
- `root` is the administrator
- `/root` is that user's home

[Users and Permissions](./users-and-permissions.md) explains what root can do.

## Try It Yourself

Do these as your own user. Try each one, then click **Answer**.

**1.** List what's in the root directory.

<details><summary>Answer</summary>

```bash
ls /
```
</details>

**2.** Go to `/var/log`. Then go to `/var/lib` using `..`

<details><summary>Answer</summary>

```bash
cd /var/log
cd ../lib

# Verify
pwd                    # /var/lib
```
`..` takes you up to `/var`, then `lib` takes you down into `/var/lib`.
</details>

**3.** Read `/etc/hostname` with an absolute path. Then read it with a relative path.

<details><summary>Answer</summary>

```bash
cat /etc/hostname

cd /etc
cat hostname
```
Both show the same file.
</details>

**4.** Find where the `passwd` command is installed.

<details><summary>Answer</summary>

```bash
type passwd            # /usr/bin/passwd
```
</details>

**5.** Show which disk `/etc` is on.

<details><summary>Answer</summary>

```bash
df -h /etc
```
The first column is the disk. The last column is the directory it's attached to.
</details>

**6.** Read `/proc/uptime`, wait a few seconds, then read it again.

<details><summary>Answer</summary>

```bash
cat /proc/uptime
cat /proc/uptime
```
The first number is how many seconds the system has been running, so it goes up. Files in `/proc` aren't on your disk. Linux makes them when you read them.
</details>

## What Next

Go back to [New to Linux](./new-to-linux.md#4-how-to-read-a-command) and learn how to read a command.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
