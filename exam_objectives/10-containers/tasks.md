# 10 - Manage Containers (RHEL 9)

Prep: create user `haruna` on node2 with password `hoppy`. Task 1 needs the optional `repo` VM from the [setup guide](../../mock-exam/setup.md).

## In Plain Words
- An **image** is a ready-made package with an app and everything it needs.
- A **container** is a running copy of an image.
- A **Containerfile** is the list of steps used to build an image.
- **Rootless** means a normal user runs the container, not root.
- **8000 → 80** means port 8000 on the server goes to port 80 inside the container.
- A **volume** shares a directory on the server with the container, so the data stays when the container is removed.

## Task 1: Container Image Creation
As user haruna on node2, build image `web_image` using Containerfile from http://repo.rhcsa.home/containers/Containerfile

## Task 2: Systemd Rootless Container
Deploy `haruna_web` container:
- Port mapping: 8000 → 80
- Volume: /opt/user_files → /opt/userfiles
- Run as systemd service that starts on boot

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
