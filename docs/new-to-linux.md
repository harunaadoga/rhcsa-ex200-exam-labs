# New to Linux? Start Here

Never used Linux before? Do this page first, then go to [lab 01](../exam_objectives/01-essential-tools/tasks.md). You need one VM, and there's no script to run.

## 1. Get a Linux VM

A virtual machine (VM) is a computer that runs inside your own computer. You can break it and nothing happens to your real one.

Linux comes in many versions, called **distributions** or distros. They mostly work the same way, and everything on this page works on both families below:

| Family | Distros | Installs software with |
|---|---|---|
| Debian | Debian, Ubuntu, Linux Mint | `apt` |
| Red Hat | RHEL, Rocky Linux, AlmaLinux, Fedora | `dnf` |

Create **one VM** with the one you like. **Planning to do the RHCSA?** Use RHEL, Rocky Linux or AlmaLinux 10, because the labs need it. The [setup guide](../mock-exam/setup.md) shows how. Build `node1` only, you don't need the others yet.

During the install, create a user for yourself who can use `sudo`:

- **RHEL, Rocky Linux and AlmaLinux:** tick the box that makes them an administrator
- **Ubuntu and Mint:** the first user can already use it
- **Debian:** leave the root password empty when it asks

Then log in as that user. You'll see something like this:

```
[haruna@node1 ~]$        # RHEL, Rocky Linux, AlmaLinux
haruna@node1:~$          # Debian, Ubuntu, Mint
```

That's the **prompt**. It shows your user, the server name and the folder you're in. `~` means your home directory. Type a command after the `$` and press Enter.

## 2. Words You'll See

You don't need to memorise these. Knowing the right word helps you search for help.

| Word | What it means |
|---|---|
| **Kernel** | The core of Linux. It talks to the hardware and runs your programs |
| **Distribution (distro)** | The kernel plus the software around it, like RHEL or Ubuntu |
| **Terminal** | The window you type commands in |
| **Shell** | The program that reads what you type and runs it. On these distros it's **bash** |
| **Package** | Software, ready to install |
| **Desktop environment** | The windows, icons and menus, like GNOME. Servers often don't have one |
| **Server** | A computer that does a job for other computers, like hosting a website |

## 3. Where Things Live

Linux calls folders **directories**. There's no `C:` drive. Everything starts at `/`, and other disks are attached to a directory. That's called **mounting**.

| Directory | What's in it |
|---|---|
| `/home` | Each user's own files |
| `/root` | The root user's home |
| `/etc` | Settings for the system |
| `/var/log` | Logs |
| `/tmp` | Temporary files |

Want to see the whole tree, and how it compares to Windows? Read [The Linux File System](./linux-file-system.md).

## 4. How to Read a Command

Most commands are programs installed on your system. You type the name, then tell it what to do:

```
ls     -l        /etc
│      │         │
│      │         └── what to work on
│      └── an option, it changes how the command works
└── the command
```

So `ls -l /etc` means "list what's in `/etc`, with details".

- **Spaces matter.** `ls-l` gives you `command not found`.
- **You can join short options.** `ls -l -a` is the same as `ls -la`.
- **Some options are whole words**, with two dashes: `ls --all` is the same as `ls -a`.
- **Not sure what an option does?** Try `ls --help` or `man ls`.

**Copied a command from the internet or AI?** Read each part before you run it, above all if it starts with `sudo`. It may be for a different distro.

## 5. The Commands You Need First

[![Watch first](https://img.shields.io/badge/Watch%20first-red?logo=youtube&logoColor=white)](https://www.youtube.com/watch?v=0BvZ1FKAYoA) [20 Linux commands for beginners](https://www.youtube.com/watch?v=0BvZ1FKAYoA)

The video uses `nano` and `ifconfig`. In these labs, use `vi` to edit files and `ip a` to see your IP address.

Names are case sensitive, so `Notes.txt` and `notes.txt` are two different files.

| Command | Short for | What it does | Example |
|---|---|---|---|
| `pwd` | print working directory | Shows where you are | `pwd` |
| `ls` | list | Lists files. `-l` adds details, `-a` adds hidden files | `ls -la` |
| `cd` | change directory | Moves to another directory. `..` is one level up | `cd /etc` |
| `mkdir` | make directory | Makes a directory | `mkdir notes` |
| `touch` | | Makes an empty file | `touch file1` |
| `cp` | copy | Copies a file | `cp file1 file2` |
| `mv` | move | Moves or renames a file | `mv file1 old1` |
| `rm` | remove | Deletes a file. There's no recycle bin | `rm file2` |
| `cat` | concatenate, which means join together | Shows a whole file | `cat /etc/hostname` |
| `less` | | Reads a long file. Press `q` to quit | `less /etc/services` |
| `vi` | | Edits a file | `vi notes.txt` |
| `man` | manual | Opens the manual for a command. Press `q` to quit | `man ls` |
| `sudo` | | Runs one command as root | `sudo ls /root` |

**Root** is the administrator of a Linux system and can change anything. Your own user can't, so you put `sudo` in front of a command when it needs root.

**Two keys that save you time:** press `Tab` to finish a name for you, and the up arrow to bring back your last command.

## 6. Edit a File with vi

`nano` is easier, but `vi` is on almost every Linux server, and you'll use it in almost every lab.

1. Open the file: `vi notes.txt`
2. Press `i`, then type your text
3. Press `Esc` when you finish typing
4. Type `:wq` and press Enter to save and quit

Made a mess? Press `Esc`, type `:q!` and press Enter. It quits without saving.

## 7. Search and Combine

**Look inside files and find things:**

| Command | What it does | Example |
|---|---|---|
| `head` | Shows the first 10 lines. `-3` shows 3 | `head -3 /etc/passwd` |
| `tail` | Shows the last 10 lines | `tail /etc/passwd` |
| `grep` | Shows only the lines with a word in them | `grep root /etc/passwd` |
| `find` | Finds files by name | `find /etc -name hostname` |
| `wc -l` | Counts lines | `wc -l /etc/passwd` |

`grep` looks **inside** files. `find` looks for the **files themselves**.

**Match many files with `*`.** It means "anything", so `ls *.txt` lists every file that ends in `.txt`. Always run `ls` with it first, before you use it with `rm`.

**Save what a command shows:**
```bash
ls /etc > list.txt         # makes the file, or replaces what's in it
echo "done" >> list.txt    # adds to the end
```
**Be careful with `>`.** It replaces the file without asking.

**Join commands with `|`.** It's called a **pipe**. It sends what the first command shows to the second:
```bash
ls /etc | less             # read a long list one page at a time
ls /etc | grep host        # show only the names with "host" in them
ls /etc | wc -l            # count them
```

## 8. Install Software

On Windows, you download an installer from a website. On Linux, you ask for the software by name. It comes from a **repository**, a trusted place your distro gets its software from. The program that does this is the **package manager**.

`tree` shows directories as a tree. Here it is on both families:

| What you want to do | Debian, Ubuntu, Mint | RHEL, Rocky, AlmaLinux, Fedora |
|---|---|---|
| Search for software | `apt search tree` | `dnf search tree` |
| See what it is | `apt show tree` | `dnf info tree` |
| Install it | `sudo apt install tree` | `sudo dnf install tree` |
| Find the command | `type tree` | `type tree` |
| List every file it installed | `dpkg -L tree` | `rpm -ql tree` |
| Remove it | `sudo apt remove tree` | `sudo dnf remove tree` |

On Debian, Ubuntu and Mint, run `sudo apt update` first. On RHEL, register the system first, or `dnf` has nowhere to get software from.

**`update` doesn't mean the same thing on both.** `apt update` only gets the latest list of software, and `apt upgrade` installs the updates. `dnf update` installs the updates.

**Where did it go?** An app doesn't get its own folder. The command goes in `/usr/bin`, settings go in `/etc`, and the manual goes in `/usr/share/man`. The package manager remembers every file, so it can remove them for you.

**You'll see different kinds of software files.** `.deb` is for Debian, Ubuntu and Mint. `.rpm` is for the Red Hat family. **Flatpak** and **AppImage** work on most distros. Start with `apt` or `dnf`, and use the others only when you need them.

**Can't find it?** Try **Flatpak** next, which works on most distros. Download from a website only if you trust it.

## 9. Try It Yourself

Do these in order, as your own user. Try each one, then click **Answer**.

**1.** Show which directory you're in, then list everything in it, with details and hidden files.

<details><summary>Answer</summary>

```bash
pwd
ls -la
```
</details>

**2.** Make a directory called `practice` and move into it.

<details><summary>Answer</summary>

```bash
mkdir practice
cd practice

# Verify
pwd
```
</details>

**3.** Make two empty files, `notes.txt` and `todo.txt`.

<details><summary>Answer</summary>

```bash
touch notes.txt todo.txt

# Verify
ls -l
```
</details>

**4.** Open `notes.txt` in `vi`, write three lines about why you're learning Linux, then save and quit.

<details><summary>Answer</summary>

```bash
vi notes.txt
```
Press `i`, type your three lines, press `Esc`, then type `:wq` and press Enter.
```bash
# Verify
cat notes.txt
```
</details>

**5.** Copy `notes.txt` to `backup.txt`.

<details><summary>Answer</summary>

```bash
cp notes.txt backup.txt

# Verify
cat backup.txt
```
</details>

**6.** Make a directory called `old`. Move `todo.txt` into it, then rename it to `done.txt`.

<details><summary>Answer</summary>

```bash
mkdir old
mv todo.txt old/
mv old/todo.txt old/done.txt

# Verify
ls old
```
</details>

**7.** Read `/etc/services` one page at a time, find the word `https` in it, then quit.

<details><summary>Answer</summary>

```bash
less /etc/services
```
Type `/https` and press Enter to search. Press `n` for the next match and `q` to quit.
</details>

**8.** List the files in `/root`. It fails. Read the error, then do it the right way.

<details><summary>Answer</summary>

```bash
ls /root
# ls: cannot open directory '/root': Permission denied

sudo ls -a /root
```
`/root` belongs to root, so your user can't open it. `sudo` asks for **your** password. Nothing shows while you type it, and that's normal.
</details>

**9.** Use the manual to find the `ls` option that shows sizes in a readable way, like `4.0K`. Then use it on `/etc`.

<details><summary>Answer</summary>

```bash
man ls
```
Type `/human` and press Enter. It's `-h`, and you use it with `-l`. Press `q` to quit.
```bash
ls -lh /etc
```
</details>

**10.** What does each part of `ls -lh /var/log` do? Say it out loud first, then run it.

<details><summary>Answer</summary>

- `ls` lists files
- `-l` adds details, and `-h` makes the sizes easy to read
- `/var/log` is the directory to list

```bash
ls -lh /var/log
```
</details>

**11.** Install `tree` and use it on `/etc`. Find where it was installed, list its files, then remove it.

<details><summary>Answer</summary>

**Debian, Ubuntu and Mint:**
```bash
sudo apt update
sudo apt install tree
tree /etc
type tree              # /usr/bin/tree
dpkg -L tree
sudo apt remove tree
```

**RHEL, Rocky Linux, AlmaLinux and Fedora:**
```bash
sudo dnf install tree
tree /etc
type tree              # /usr/bin/tree
rpm -ql tree
sudo dnf remove tree
```
`tree` can't open a few directories in `/etc` as your own user. That's normal.
</details>

**12.** Find the file called `hostname` somewhere in `/etc`. You'll see some `Permission denied` lines. Why?

<details><summary>Answer</summary>

```bash
find /etc -name hostname
# /etc/hostname
```
`find` looks in every directory, and your user can't open some of them. Run it with `sudo` to search them all:
```bash
sudo find /etc -name hostname
```
</details>

**13.** Count how many users on your system can't log in. Their line in `/etc/passwd` has `nologin` in it.

<details><summary>Answer</summary>

```bash
grep nologin /etc/passwd | wc -l
```
These are system users. They run services, so nobody logs in as them. [Users and Permissions](./users-and-permissions.md) explains why.
</details>

**14.** Save those lines to `system-users.txt`. Then show only the last 2.

<details><summary>Answer</summary>

```bash
grep nologin /etc/passwd > system-users.txt

# Verify
tail -2 system-users.txt
```
</details>

**15.** Go back to your home directory and delete `practice` and everything in it.

<details><summary>Answer</summary>

```bash
cd
rm -r practice

# Verify
ls
```
`cd` on its own takes you home. `rm -r` deletes a directory and everything inside it, so always check the name before you press Enter.
</details>

## When Something Goes Wrong

| You see | It usually means |
|---|---|
| `command not found` | A typing mistake, or it isn't installed |
| `No such file or directory` | Wrong name or wrong place. Check with `pwd` and `ls` |
| `Permission denied` | You don't have access to it. Check with `ls -l`. Use `sudo` only if you're changing the system |
| You typed `cat` with no file name and nothing happens | It's waiting for you to type. Press `Ctrl+C` |
| `^X` at the bottom of the screen | You're in `nano`. `^` means `Ctrl`, so press `Ctrl+X` to leave |
| You're stuck in `vi` | Press `Esc`, type `:q!` and press Enter |
| `Ctrl+C` doesn't copy | In most terminals, copy is `Ctrl+Shift+C` and paste is `Ctrl+Shift+V`. `Ctrl+C` stops a command |
| The terminal is stuck | Press `Ctrl+C` to stop the command, or `q` if you're reading a file |

## What Next

Next, read [Users and Permissions](./users-and-permissions.md). It explains `sudo` and what `drwxr-xr-x` means.

Can you do the 15 tasks without looking? Take a snapshot of your VM and follow the [study order](./study-order.md).

Stuck? Ask in [Discussions](https://github.com/harunaadoga/rhcsa-ex200-exam-labs/discussions). No question is too basic.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
