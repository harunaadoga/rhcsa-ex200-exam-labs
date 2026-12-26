# 08 - Manage Users and Groups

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
