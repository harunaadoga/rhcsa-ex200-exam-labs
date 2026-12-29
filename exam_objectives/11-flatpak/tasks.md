# 11 - Manage Software - Flatpak (RHEL 10)

## In Plain Words
- **Flatpak** is another way to install apps. Each app comes with what it needs and runs in its own sandbox.
- A **remote** is where the apps come from. Flathub is the biggest one.
- A **runtime** is a set of shared files that apps need. It gets installed with the first app that uses it.
- **System-wide** means every user gets the app. With `--user`, only you get it.

## Task 1: Configure Repositories
- 1.1 Install Flatpak
- 1.2 Add Flathub repository
- 1.3 Add the RHEL Flatpak repository (`https://flatpaks.redhat.io/rhel.flatpakrepo`)
- 1.4 Verify all remotes

## Task 2: Install & Manage Packages
- 2.1 Search for Firefox
- 2.2 Install Firefox from Flathub
- 2.3 List installed Flatpaks
- 2.4 Update Firefox
- 2.5 Remove Firefox and clean unused runtimes

## Extra practice (no video)

## Task 3: Flatpak for One User
Flatpak must be installed first (Task 1.1).

- 3.1 As `hadoga`, add the Flathub repository with the name `flathub-user`, for `hadoga` only.
- 3.2 As `hadoga`, install Firefox from `flathub-user`, for `hadoga` only.
- 3.3 As root, check that `flathub-user` isn't in the system-wide remotes.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
