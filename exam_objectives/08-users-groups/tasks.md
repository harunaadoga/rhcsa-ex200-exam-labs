# 08 - Manage Users and Groups

## In Plain Words
- Every user has a number, called a **UID**.
- A user has one **primary group**, and can be in other groups too. Those are **supplementary groups**.
- The **login shell** is what starts when a user logs in. With `/sbin/nologin` they can't log in.
- **Maximum password age** is how many days before a user must change their password.
- `/etc/login.defs` only affects users you create later. `chage` changes users who already exist.

## User/Group Creation
Create group `sharegroup` and users:
- haruna (no login shell, not in sharegroup)
- umar (member of sharegroup)
- adoga (UID 4444, member of sharegroup)

All users password: `persward`  
Change adoga's password to `perfect`

## Password Policies
- Minimum password length: 8 characters
- Maximum password age for new users: 30 days
- Maximum password age for haruna, umar and adoga: 30 days

## Cleanup
- Remove umar from sharegroup
- Delete sharegroup
- Delete user haruna with home directory

---

From [RHCSA EX200 Exam Labs](https://github.com/harunaadoga/rhcsa-ex200-exam-labs) by Haruna Adoga
