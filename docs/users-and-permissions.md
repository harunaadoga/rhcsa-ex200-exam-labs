# Users and Permissions

**Linux was built for many users on one computer.** Permissions decide who can read, change or run each file.

## Who Are You?

`whoami` shows your username. `id` shows your groups too.

There are three kinds of user:

- **You**, a normal user
- **root**, the administrator, who can do almost anything
- **System users**, which run services. If one service is broken into, it can't touch everything else

A **group** is a set of users who share access. Every user is listed in `/etc/passwd`.

## `sudo` or `su`?

| Command | What it does | Password |
|---|---|---|
| `sudo command` | Runs one command as root | Yours |
| `su - anna` | Switches to the user `anna` | Anna's |

Use `sudo` when you can. Type `exit` to leave `su`. You can only use `sudo` if you've been given access: that's the `wheel` group on RHEL and the `sudo` group on Ubuntu.

## What Does `drwxr-xr-x` Mean?

Run `ls -l` and you see this at the start of each line:

```
d   rwx   r-x   r-x
│   │     │     │
│   │     │     └── others: everyone else
│   │     └── group: users in the file's group
│   └── owner: the user who owns it
└── d is a directory, - is a file
```

| Letter | On a file | On a directory |
|---|---|---|
| `r` | Read it | List what's in it |
| `w` | Change it | Add and delete files in it |
| `x` | Run it | Enter it |
| `-` | Not allowed | Not allowed |

## Change Permissions

`u` is the owner, `g` is the group, `o` is others. `+` adds, `-` removes.

```bash
chmod u+x hello.sh        # the owner can run it
chmod o-r notes.txt       # others can't read it
```

You'll also see numbers: `r` is 4, `w` is 2, `x` is 1. Add them up for owner, group and others.

| Number | Letters | Good for |
|---|---|---|
| `600` | `rw-------` | Private files |
| `644` | `rw-r--r--` | Normal files |
| `755` | `rwxr-xr-x` | Scripts and directories |

**Don't use `chmod 777` to fix an error.** It lets every user change the file.

## Change the Owner

```bash
sudo chown anna notes.txt          # new owner
sudo chown anna:devs notes.txt     # new owner and group
```

## Try It Yourself

Do these as your own user, in your home directory. Try each one, then click **Answer**.

**1.** Show your username and your groups.

<details><summary>Answer</summary>

```bash
whoami
id
```
</details>

**2.** Look at the permissions of `/etc/passwd`. Who can change it?

<details><summary>Answer</summary>

```bash
ls -l /etc/passwd      # -rw-r--r-- ... root root
```
Only the owner has `w`, and the owner is root. Everyone else can only read it.
</details>

**3.** Try to read `/etc/shadow`. It fails. Use `ls -l` to see why.

<details><summary>Answer</summary>

```bash
cat /etc/shadow
# cat: /etc/shadow: Permission denied

ls -l /etc/shadow
```
It belongs to root, and others have no permissions on it. This file holds the passwords in a scrambled form, so normal users can't read it.
</details>

**4.** Use `vi` to make a file called `hello.sh` with one line in it: `echo hello`. Run it with `./hello.sh`. Read the error, then fix it.

<details><summary>Answer</summary>

```bash
vi hello.sh
./hello.sh
# Permission denied

chmod u+x hello.sh
./hello.sh             # hello
```
A new file can't be run until you add `x`. `./` means "in this directory".
</details>

**5.** Make a file called `secret.txt`. Use numbers so that only you can read and change it.

<details><summary>Answer</summary>

```bash
touch secret.txt
chmod 600 secret.txt

# Verify
ls -l secret.txt       # -rw-------
```
</details>

**6.** Make a directory called `private` and remove your own `x` from it. Try to enter it, then put the `x` back.

<details><summary>Answer</summary>

```bash
mkdir private
chmod u-x private
cd private
# Permission denied

chmod u+x private
cd private

# Verify
pwd
```
</details>

## What Next

Back to [New to Linux](./new-to-linux.md). Finished it? Follow the [study order](./study-order.md).

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
