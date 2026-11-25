# 04 — University Users and Security Groups

## Goal

Organize fictional university accounts and create security groups
that can later be used to assign resource access.

## Organizational units

In Active Directory Users and Computers, created an
Alderbrook University organizational unit (OU) under
ad.alderbrook.test.

Created four OUs inside it:

| OU | Purpose |
|---|---|
| Students | Student accounts |
| Faculty | Faculty accounts |
| Staff | Staff accounts |
| Groups | Security groups |

Kept Protect container from accidental deletion enabled for each OU.

<img width="985" height="741" alt="Screenshot 2026-11-24 at 5 43 54 PM" src="https://github.com/user-attachments/assets/96b7c580-e962-4e7e-9a8b-f16e97359fc8" />


*Organized the lab into Students, Faculty, Staff, and Groups OUs.*

## User accounts

Created six fictional users in their corresponding OUs using
Action → New → User.

| OU | Name | Username |
|---|---|---|
| Students | Maya Chen | maya.chen |
| Students | Jordan Davis | jordan.davis |
| Faculty | Elena Rivera | elena.rivera |
| Faculty | Marcus Bennett | marcus.bennett |
| Staff | Priya Shah | priya.shah |
| Staff | Noah Brooks | noah.brooks |

Used the logon suffix @ad.alderbrook.test.

Assigned unique temporary passwords, stored them privately, and
selected User must change password at next logon.

## Security groups

Created these groups inside the Groups OU using
Action → New → Group:

| Group | Scope | Type |
|---|---|---|
| Students | Global | Security |
| Faculty | Global | Security |
| Staff | Global | Security |

<img width="979" height="688" alt="Screenshot 2026-11-24 at 6 26 04 PM" src="https://github.com/user-attachments/assets/2f00623b-0e91-44ad-af7d-34a1671c254f" />


*Created security groups for assigning access by university role.*

## Group membership

Opened each group's Properties → Members → Add, entered the
corresponding usernames, and used Check Names before saving.

| Group | Members |
|---|---|
| Students | Maya Chen, Jordan Davis |
| Faculty | Elena Rivera, Marcus Bennett |
| Staff | Priya Shah, Noah Brooks |

## Verification

Ran these read-only PowerShell commands:

```powershell
Get-ADGroupMember -Identity Students | Select-Object Name, SamAccountName
Get-ADGroupMember -Identity Faculty | Select-Object Name, SamAccountName
Get-ADGroupMember -Identity Staff | Select-Object Name, SamAccountName
```

Each command returned the expected two members and their usernames.

<img width="1000" height="530" alt="Screenshot 2026-11-24 at 6 33 23 PM" src="https://github.com/user-attachments/assets/5e397c87-45a9-439a-8a5c-70717398e645" />


*Verified Students, Faculty, and Staff group membership using PowerShell.*

## Next steps

Configure sample folder permissions using the security groups,
then test allowed and denied access.
