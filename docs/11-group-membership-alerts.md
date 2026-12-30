# Automated Staff Group Membership Alerts

## Goal

Detect additions to the Staff security group and record who made
the change, which account was added, and when it happened.

The Staff group grants access to StaffRecords, making membership
changes useful events to review.

## Environment

- Server: AU-DC01
- Domain: ad.alderbrook.test
- Monitored group: Staff
- Group scope and category: Global / Security
- Tools: Windows PowerShell, Active Directory, and Task Scheduler

## Script

[View StaffGroupChanges.ps1](../scripts/StaffGroupChanges.ps1)

Local script path:

```text
C:\Scripts\StaffGroupChanges.ps1
```

## Audit Configuration

Checked security-group management auditing:

```powershell
auditpol /get /subcategory:"Security Group Management"
```

Success auditing was already enabled, so no change was required.

Verified the Staff group:

```powershell
Get-ADGroup Staff |
    Select-Object Name, GroupScope, GroupCategory
```

The group was Global / Security. Additions to this type of group
are recorded as Security event 4728 when auditing is enabled.

<img width="875" height="352" alt="Screenshot 2026-12-30 at 6 21 16 AM" src="https://github.com/user-attachments/assets/43c85a7d-b859-431d-88ba-9ad5ebd66cf5" />


## Test Account

Created a dedicated disabled account:

```powershell
New-ADUser `
    -Name "Staff Alert Test" `
    -SamAccountName "staff.alert.test" `
    -Path "OU=Staff,OU=Alderbrook University,DC=ad,DC=alderbrook,DC=test" `
    -Description "Disabled account for group alert testing" `
    -Enabled $false
```

Verified:

```powershell
Get-ADUser staff.alert.test |
    Select-Object Name, SamAccountName, Enabled
```

The account remained disabled throughout testing. No employee
sign-in or password was needed to generate the membership events.

<img width="751" height="365" alt="Screenshot 2026-12-30 at 6 25 37 AM" src="https://github.com/user-attachments/assets/1ad1b7e2-dcc1-4bc7-9ff6-45f31571fe40" />


## How the Script Works

The script:

1. Retrieves the Staff group's SID to identify the monitored group.
2. Queries Security event 4728 from the previous 24 hours.
3. Reads named fields from each event's XML.
4. Selects additions to the Staff group.
5. Skips event-record IDs already present in the report.
6. Appends new alert records to a CSV.
7. Displays a warning during interactive execution.

Report location:

```text
C:\Reports\StaffGroupAlerts\StaffGroupAlerts.csv
```

The CSV is the persistent alert output. 

## Manual Test

Added the test account:

```powershell
Add-ADGroupMember -Identity Staff -Members staff.alert.test
```

Ran the script:

```powershell
C:\Scripts\StaffGroupChanges.ps1
```

The script displayed a warning and reported:

```text
New alerts recorded: 1
```

<img width="901" height="117" alt="Screenshot 2026-12-30 at 6 48 13 AM" src="https://github.com/user-attachments/assets/1fc70f6d-f37b-4f55-9fac-819d233a01c8" />


Reviewed the CSV:

```powershell
Import-Csv C:\Reports\StaffGroupAlerts\StaffGroupAlerts.csv |
    Format-List
```

The alert recorded:

| Field | Observed value |
|---|---|
| Event ID | 4728 |
| Event time | December 30, 2026, 6:47:22 AM |
| Record ID | 13418 |
| Changed by | ALDERBROOK\Administrator |
| Added member | Staff Alert Test |
| Group | Staff |
| Review status | Needs review |

<img width="844" height="259" alt="Screenshot 2026-12-30 at 6 49 12 AM" src="https://github.com/user-attachments/assets/28a86ef8-49e7-441b-8a8b-86202303d68f" />


## Duplicate Handling

Ran the script again without another membership change.

The result was:

```text
New alerts recorded: 0
```

The existing event was not added again because its RecordId was
already present in the CSV.

<img width="599" height="111" alt="Screenshot 2026-12-30 at 6 49 29 AM" src="https://github.com/user-attachments/assets/2d855b49-4c48-4e99-8083-bb0a17ae7e7c" />


Removed the test membership before the scheduled test:

```powershell
Remove-ADGroupMember Staff -Members staff.alert.test
```

## Scheduled Task Configuration

Created the task on AU-DC01:

| Setting | Configuration |
|---|---|
| Name | Alderbrook - Monitor Staff Group Changes |
| Identity | Configured administrator account |
| Logon option | Run only when user is logged on |
| Privileges | Run with highest privileges |
| Trigger | Daily at 7:05 AM |
| Repetition | Every 1 minute for 1 day |
| Action | Start Windows PowerShell |
| Overlapping runs | Do not start a new instance |

Program:

```text
C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe
```

Arguments:

```text
-NoProfile -NonInteractive -File "C:\Scripts\StaffGroupChanges.ps1"
```

Used a one-minute interval for quick lab verification.

<img width="626" height="477" alt="Screenshot 2026-12-30 at 7 03 00 AM" src="https://github.com/user-attachments/assets/fb830271-47d8-4f80-9661-7fa31e512590" />


## Automatic Detection Test

Added the test account to Staff again:

```powershell
Get-Date
Add-ADGroupMember Staff -Members staff.alert.test
```

Left the administrator signed in and waited without manually
running the monitoring script.

Reviewed the CSV and found a second alert:

| Test | Membership event time | Record ID |
|---|---|---|
| Manual test | 6:47:22 AM | 13418 |
| Scheduled test | 7:05:50 AM | 13571 |

The distinct RecordIds identify two separate membership additions.

TimeCreated records when the membership event occurred, not when
the script processed it.

<img width="865" height="470" alt="Screenshot 2026-12-30 at 7 06 40 AM" src="https://github.com/user-attachments/assets/3cfd02ac-eb04-4054-863f-ac9e6c3e5344" />


Task Scheduler showed repeated successful executions triggered
by Time schedule, confirming automatic execution.

<img width="736" height="439" alt="Screenshot 2026-12-30 at 7 10 31 AM" src="https://github.com/user-attachments/assets/df084479-ce48-4d2c-b06b-8d0e66743746" />


## Cleanup

Removed the test account from Staff:

```powershell
Remove-ADGroupMember Staff -Members staff.alert.test
```

Verified the remaining membership:

```powershell
Get-ADGroupMember Staff |
    Select-Object Name, SamAccountName
```

Only Priya Shah and Noah Brooks remained.

Retained the disabled test account for possible future exercises.

The script monitors additions only; membership removals do not
produce alerts in this version.

<img width="940" height="219" alt="Screenshot 2026-12-30 at 7 07 40 AM" src="https://github.com/user-attachments/assets/418330ac-9e2d-4867-8446-23212e873edf" />


## Results

| Check | Expected result | Actual result |
|---|---|---|
| Detect the initial Staff addition | One new alert | One new alert |
| Identify administrator and added account | Details recorded | Details recorded |
| Repeat scan without a new addition | No duplicate alert | Zero new alerts |
| Detect another addition through the schedule | New alert | Record 13571 recorded |
| Scheduled execution | Successful | Success |
| Remove test membership | Test account absent | Only Priya and Noah remained |

## Limitations

- The task runs only while the configured administrator is signed in.
- The script checks a rolling 24-hour window. Events can be missed
  after longer monitoring gaps or if they are no longer retained.
- The task uses an administrator account for this demonstration.
  A production design would use a dedicated identity with limited
  permissions.
- Alert delivery is limited to the local CSV report.


