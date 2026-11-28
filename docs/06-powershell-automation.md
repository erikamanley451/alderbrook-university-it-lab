# PowerShell Automation: University User Report

## Goal

Automate reporting of the fictional university's Students, Faculty,
and Staff group members instead of checking each group manually.

## Environment

- Server: AU-DC01
- Operating system: Windows Server 2022
- Domain: ad.alderbrook.test
- Tools: Windows PowerShell and the ActiveDirectory module

## Script

[View Export-UniversityUsers.ps1](../scripts/Export-UniversityUsers.ps1)

The script:

1. Imports the ActiveDirectory module.
2. Creates C:\Reports if the folder does not exist.
3. Retrieves direct user members of Students, Faculty, and Staff.
4. Collects each user's name, username, group, and enabled status.
5. Sorts the results by group and name.
6. Exports a timestamped CSV file.
7. Displays the results, membership row count, and report location.

Each row represents a user membership in one of the three selected
groups. The script reports direct memberships, not nested group
memberships or every group in the domain.

## Running the Script

I saved the script on AU-DC01 at:

```text
C:\Scripts\Export-UniversityUsers.ps1
```

I ran it from Windows PowerShell while signed in as the domain
administrator:

```powershell
C:\Scripts\Export-UniversityUsers.ps1
```

## Results

The script successfully exported six membership rows:

| Name | Username | Group | Enabled |
|---|---|---|---|
| Elena Rivera | elena.rivera | Faculty | True |
| Marcus Bennett | marcus.bennett | Faculty | True |
| Noah Brooks | noah.brooks | Staff | True |
| Priya Shah | priya.shah | Staff | True |
| Jordan Davis | jordan.davis | Students | True |
| Maya Chen | maya.chen | Students | True |

The report was saved as:

```text
C:\Reports\UniversityUsers-20261128-102044.csv
```

The filename includes the run date and time.

## Verification

- Confirmed PowerShell reported six membership rows.
- Confirmed the CSV existed in C:\Reports.
- Opened the CSV in Notepad.
- Confirmed the CSV contained the expected headers and all six users.
- Confirmed the exported groups matched the configured memberships.
- Confirmed all six exported accounts were enabled.

### PowerShell Output

<img width="726" height="414" alt="Screenshot 2026-11-28 at 10 22 43 AM" src="https://github.com/user-attachments/assets/98334393-80e2-4f39-8cec-4b7c1925bb14" />


### Exported CSV

<img width="765" height="450" alt="Screenshot 2026-11-28 at 10 22 21 AM" src="https://github.com/user-attachments/assets/58a1f020-1c03-492a-9bb0-c903ddcd25f3" />


## What I Learned

- How to retrieve Active Directory group members with PowerShell.
- How to collect user account properties.
- How to use loops and custom objects to build a report.
- How to export structured data to CSV.
- How to verify an automation task against expected results.

