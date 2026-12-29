# 02 - Create Simple Shell Scripts

All tasks on node1, as root.

## In Plain Words
- A **script** is a file with commands in it. Bash runs them from top to bottom.
- `#!/bin/bash` on the first line tells the system to run it with Bash.
- `chmod +x` makes the script executable, so you can run it.
- `$1` is the first word you type after the script's name. In `./career.sh me`, `$1` is `me`.
- `if` checks something and picks what to do next. Leave a space after `[` and before `]`.

## Task 1: Size-Based File Search
- 1.1 Create a script `/root/sized_files.sh` that finds files in /usr larger than 30KB but smaller than 50KB.
- 1.2 The script must save the results to `/root/sized_files.txt`.

## Task 2: Conditional Script
- 2.1 Create `/root/career.sh` that:
   - Outputs `Yes, I'm a Systems Engineer.` when run with `./career.sh me`
   - Outputs `Okay, they do cloud engineering.` when run with `./career.sh they`
   - Outputs `Usage: ./career.sh me|they` for any other argument, or no argument

## Task 3: Users and Groups Scripts
- 3.1 Create a script `/root/users.sh` that creates these users (username:UID:supplementary groups) and their groups:
   - `maryam:2030:hpc_admin,hpc_managers`
   - `adam:2040:sysadmin`
   - `jacob:2050:hpc_admin`

- 3.2 Create a script `/root/passwords.sh` that sets the password of maryam, adam and jacob to `Password@1`.

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
