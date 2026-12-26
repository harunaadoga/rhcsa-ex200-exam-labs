# Solutions - 11 Manage Software - Flatpak (RHEL 10)

> Run as root on node1. Installing as root installs system-wide.
>
> `dnf install` needs a working repo. Rocky Linux and AlmaLinux have one out of the box. On RHEL, either register the system or set up the lab repos first ([lab 06](../06-deploy-maintain/tasks.md), Task 2).
>
> On Rocky Linux or AlmaLinux you can still add the RHEL remote, but installing apps from it needs a Red Hat account (`podman login registry.redhat.io`). Flathub works on all three.

## Task 1: Configure Repositories

```bash
# 1.1 Install Flatpak
dnf install -y flatpak

# 1.2 Add Flathub
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# 1.3 Add RHEL Flatpak repository
flatpak remote-add --if-not-exists rhel https://flatpaks.redhat.io/rhel.flatpakrepo

# 1.4 Verify
flatpak remotes             # flathub and rhel listed
```

## Task 2: Install & Manage Packages

```bash
# 2.1 Search
flatpak search firefox

# 2.2 Install from Flathub
flatpak install -y flathub org.mozilla.firefox

# 2.3 List installed apps
flatpak list --app

# 2.4 Update
flatpak update -y org.mozilla.firefox

# 2.5 Remove and clean unused runtimes
flatpak uninstall -y org.mozilla.firefox
flatpak uninstall --unused -y

# Verify
flatpak list --app          # firefox gone
flatpak list --runtime      # unused runtimes gone
```

## Extra practice (no video)

## Task 3: Flatpak for One User

Flatpak must be installed first, from Task 1.1. If you skipped Task 1, run `dnf install -y flatpak` as root.

Add `--user` to every command. It uses `hadoga`'s own Flatpak installation, in `~/.local/share/flatpak`, not the system-wide one in `/var/lib/flatpak`. No root needed.

```bash
su - hadoga
```
Wait for hadoga's prompt, then:
```bash
# 3.1 Add the repository for hadoga only
flatpak remote-add --user --if-not-exists flathub-user https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remotes --user                          # flathub-user

# 3.2 Install Firefox for hadoga only
flatpak install --user -y flathub-user org.mozilla.firefox
flatpak list --user --app                       # Firefox

exit
```

If the install prints a note that a directory is not in the search path, ignore it. That only affects desktop menus.

```bash
# 3.3 As root
flatpak remotes                                 # flathub-user is not listed
```

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
