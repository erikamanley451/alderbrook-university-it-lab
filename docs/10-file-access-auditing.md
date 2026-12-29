# File Access Auditing

## Goal

Configure Windows auditing and verify that successful file updates
and denied access attempts can be traced to individual domain users.

## Scenario

Used the existing StaffRecords share to test two situations:

- Priya Shah, a staff member, successfully updates a fictional staff file.
- Maya Chen, a student, attempts to access the file and is denied.

Reviewed the resulting Security events on the file server.

## Environment

- Domain controller and file server: AU-DC01
- Client workstation: AU-PC01
- Domain: ad.alderbrook.test
- Share: \\AU-DC01\StaffRecords
- Test file: Staff-Audit-Test.txt

## Enabling Audit Policies

Checked the original settings using administrator PowerShell on AU-DC01:

```powershell
auditpol /get /subcategory:"File System"
auditpol /get /subcategory:"File Share"
auditpol /get /subcategory:"Detailed File Share"
```

All three categories initially showed No Auditing.

Enabled successful and failed activity auditing:

```powershell
auditpol /set /subcategory:"File System" /success:enable /failure:enable
auditpol /set /subcategory:"File Share" /success:enable /failure:enable
auditpol /set /subcategory:"Detailed File Share" /success:enable /failure:enable
```

Repeated the verification commands and confirmed that all three
categories showed Success and Failure.

<img width="919" height="361" alt="Screenshot 2026-12-29 at 8 41 44 AM" src="https://github.com/user-attachments/assets/39189a1f-fbd7-44dc-ae55-61b7250d7a7c" />


## Configuring File Auditing

Created the following fictional test file:

```text
C:\AlderbrookShares\Staff Records\Staff-Audit-Test.txt
```

Initial contents:

```text
Fictional Alderbrook University staff auditing exercise.
```

Opened the file's Properties > Security > Advanced > Auditing
and added:

| Setting | Value |
|---|---|
| Principal | Everyone |
| Type | All — success and failure |
| Audited access | Full control |
| Scope | This test file |

This auditing entry selects activity to record. It does not grant
Everyone permission to access the file.

Kept the existing file access permissions.

File System auditing was targeted through the test file's audit entry.
The File Share and Detailed File Share categories apply across the
server's shares.

<img width="767" height="523" alt="Screenshot 2026-12-29 at 8 45 32 AM" src="https://github.com/user-attachments/assets/cda0ed82-3577-4dea-980e-7de359c1e547" />


## Test 1: Priya's Successful Update

Signed in to AU-PC01 as ALDERBROOK\priya.shah.

Confirmed the account and recorded the test time:

```powershell
whoami
Get-Date
```

Appended text and verified the contents:

```powershell
Add-Content -Path "\\AU-DC01\StaffRecords\Staff-Audit-Test.txt" -Value "Staff update: Priya completed the audit test." -ErrorAction Stop

Get-Content "\\AU-DC01\StaffRecords\Staff-Audit-Test.txt"
```

The update succeeded. Subsequently used Notepad to put the appended
text on a separate line and saved the file.

<img width="1307" height="401" alt="Screenshot 2026-12-29 at 8 52 39 AM" src="https://github.com/user-attachments/assets/37b017cb-7a5d-4ffa-bd46-d774d3c9a62a" />


## Test 2: Maya's Denied Access

Signed Priya out and signed in as ALDERBROOK\maya.chen.

Ran:

```powershell
whoami
Get-Date
Get-Content "\\AU-DC01\StaffRecords\Staff-Audit-Test.txt" -ErrorAction Stop
```

PowerShell returned Access is denied.

<img width="1217" height="466" alt="Screenshot 2026-12-29 at 8 56 58 AM" src="https://github.com/user-attachments/assets/c0da81c4-ebd6-463b-ae8b-745e54d55aa7" />


## Reviewing Security Events

On AU-DC01, opened:

```text
Event Viewer > Windows Logs > Security
```

Filtered events by ID, then checked the account,
resource path, access type, and audit result.


### Priya: Successful File Write

Located the following event:

| Field | Recorded value |
|---|---|
| Event ID | 4663 |
| Account | ALDERBROOK\priya.shah |
| Time | December 29, 2026, 8:54:27 AM |
| Object | C:\AlderbrookShares\Staff Records\Staff-Audit-Test.txt |
| Access | WriteData (or AddFile) |
| Access mask | 0x2 |
| Result | Audit Success |

The event records successful use of write access on the test file.
Its timestamp aligns with the later file edit, rather than specifically
identifying the earlier Add-Content command.

<img width="619" height="424" alt="Screenshot 2026-12-29 at 9 32 36 AM" src="https://github.com/user-attachments/assets/ba1a88ea-d9b7-4d5e-9bf2-a8fe5b91d087" />


<img width="619" height="430" alt="Screenshot 2026-12-29 at 9 34 01 AM" src="https://github.com/user-attachments/assets/f68a219b-6eee-4bcb-af48-946461f12fe4" />


<img width="629" height="442" alt="Screenshot 2026-12-29 at 9 32 46 AM" src="https://github.com/user-attachments/assets/1a4a92ef-05c9-40c1-a63c-f16ad7b03d00" />


### Maya: Denied Share Access Check

Located the following event:

| Field | Recorded value |
|---|---|
| Event ID | 5145 |
| Account | ALDERBROOK\maya.chen |
| Time | December 29, 2026, 8:56:38 AM |
| Share | `\\*\StaffRecords` |
| Relative target | Staff-Audit-Test.txt |
| Requested access | ReadAttributes |
| Access mask | 0x80 |
| Access-check result | Not granted |
| Result | Audit Failure |

The event shows a denied request to read file attributes through
the share during Maya's attempted access.

<img width="625" height="435" alt="Screenshot 2026-12-29 at 9 36 35 AM" src="https://github.com/user-attachments/assets/6baa2ed3-1d43-4584-b247-1f7d79a74ce5" />

<img width="623" height="437" alt="Screenshot 2026-12-29 at 9 36 50 AM" src="https://github.com/user-attachments/assets/aa65ad1e-41f2-4b37-81e0-38a8c1332150" />

<img width="624" height="437" alt="Screenshot 2026-12-29 at 9 37 03 AM" src="https://github.com/user-attachments/assets/f35bd16d-0f31-4e5b-863f-3b7775f24e4b" />


## Results

| Test | Expected result | Actual result | Audit evidence |
|---|---|---|---|
| Priya updates the file | Allowed | Allowed | Event 4663: successful WriteData |
| Maya attempts to read the file | Denied | Denied | Event 5145: ReadAttributes not granted |

Verified the client-side outcomes against server-side audit records.


## Scope

This exercise verified one successful file update and one denied
access attempt using fictional information. Logs were reviewed locally on AU-DC01. 
