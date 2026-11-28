# 05 — Shared Folder Permissions and Access Testing

## Goal

Configure shared folders for Alderbrook University and verify
that students, faculty, and staff receive the intended access.

All accounts and document contents used in this lab are fictional.

## Lab environment

| Computer | Role |
|---|---|
| AU-DC01 | Windows Server 2022 domain controller, DNS server, and lab file server |
| AU-PC01 | Windows 11 IoT Enterprise LTSC Evaluation ARM64 workstation |
| Domain | ad.alderbrook.test |

Hosting files on the domain controller is a simplification for
this lab. A larger environment would commonly use a
separate file server.

## Intended access

| Folder | Faculty | Staff | Students |
|---|---|---|---|
| Course Materials | Modify | Read | Read |
| Staff Records | No access | Modify | No access |

Administrators retain Full control.

Read access allows viewing files. Modify access also allows
creating, editing, and deleting files.

## Creating the folders

Created these folders and sample text files on AU-DC01:

| Local folder | Sample file | Network share name |
|---|---|---|
| C:\AlderbrookShares\Course Materials | Course-Information.txt | CourseMaterials |
| C:\AlderbrookShares\Staff Records | Staff-Meeting-Notes.txt | StaffRecords |

## Configuring NTFS permissions

For each folder:

1. Opened Properties → Security → Advanced.
2. Disabled inheritance and converted inherited permissions into
   explicit permissions.
3. Removed the broad Users entries and CREATOR OWNER entry.
4. Preserved SYSTEM and Administrators with Full control.
5. Added the appropriate university security groups.
6. Applied permissions to this folder, subfolders, and files.

### Course Materials

| Principal | NTFS permission |
|---|---|
| SYSTEM | Full control |
| Administrators | Full control |
| Faculty | Modify |
| Staff | Read & execute |
| Students | Read & execute |

<img width="798" height="566" alt="Screenshot 2026-11-26 at 2 36 51 PM" src="https://github.com/user-attachments/assets/85269cb6-6508-4c2f-84f5-3d48cb079328" />


*Configured Faculty with Modify access and Staff/Students with
Read & execute access.*

### Staff Records

| Principal | NTFS permission |
|---|---|
| SYSTEM | Full control |
| Administrators | Full control |
| Staff | Modify |

Faculty and Students were not granted access. No explicit Deny
entries were needed.

<img width="797" height="562" alt="Screenshot 2026-11-26 at 2 41 12 PM" src="https://github.com/user-attachments/assets/85dc14c0-4cb3-4657-b836-96eb78acc80b" />


*Restricted Staff Records to Staff, Administrators, and SYSTEM.*

## Configuring network shares

Used Properties → Sharing → Advanced Sharing to share each folder.
Removed the default Everyone entry and configured:

| Share | Principal | Share permission |
|---|---|---|
| CourseMaterials | Administrators | Full |
| CourseMaterials | Faculty | Change |
| CourseMaterials | Staff | Read |
| CourseMaterials | Students | Read |
| StaffRecords | Administrators | Full |
| StaffRecords | Staff | Change |

All entries were Allow entries.

Network access must be permitted by both the share permissions
and the NTFS permissions.

### Verifying saved share permissions

Ran on AU-DC01:

```powershell
Get-SmbShareAccess -Name CourseMaterials
Get-SmbShareAccess -Name StaffRecords
```

The output matched the planned share permissions.

<img width="711" height="300" alt="Screenshot 2026-11-27 at 4 18 44 PM" src="https://github.com/user-attachments/assets/0c01329d-69b6-4294-a86c-c2fa9fba5ccb" />


*Verified the saved network share permissions using PowerShell.*

### Verifying folder and file permissions

Ran on AU-DC01:

```powershell
icacls "C:\AlderbrookShares\Course Materials" /T
icacls "C:\AlderbrookShares\Staff Records" /T
```

Confirmed that the sample files inherited the intended permissions.
Both commands completed with zero processing failures.

The output used F for Full control, M for Modify, RX for
Read & execute, and I for inherited permissions.

<img width="763" height="398" alt="Screenshot 2026-11-27 at 4 27 28 PM" src="https://github.com/user-attachments/assets/1e94fdb1-ff84-4fe6-8d9b-3de50420b980" />


*Confirmed NTFS permissions on both folders and their sample files.*

## Preparing the test workstation

Created AU-PC01 in UTM using ARM64 virtualization, 4 GB RAM,
and an 80 GiB virtual disk.

Installed Windows 11 IoT Enterprise LTSC 2024 ARM64 Evaluation
and created a local LabAdmin account.

Installed UTM guest tools to provide virtual-device drivers.
After restarting, networking was available and Windows displayed
that the evaluation license was valid for 90 days.

Renamed the Windows computer to AU-PC01.

### Network and domain configuration

Both VMs used UTM Shared Network mode.

AU-PC01 received 192.168.64.3 through DHCP at the time of testing.
Configured its IPv4 and IPv6 DNS settings to point to AU-DC01.

Verified domain-controller discovery:

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.ad.alderbrook.test -Type SRV
```

The response identified au-dc01.ad.alderbrook.test.

Joined AU-PC01 to ad.alderbrook.test using domain administrator
credentials, then restarted the workstation.

## User access tests

Tested from AU-PC01 using normal domain-user sessions.
Signed out between users and confirmed each identity with:

```powershell
whoami
```

Users changed their temporary passwords at first sign-in.
No administrator credentials were supplied during access tests.

Used these network paths:

```text
\\AU-DC01\CourseMaterials
\\AU-DC01\StaffRecords
```

### Student — Maya Chen

| Action | Expected | Observed |
|---|---|---|
| Read the course file | Allowed | Allowed |
| Save changes to the course file | Blocked | Blocked |
| Create a file in CourseMaterials | Blocked | Blocked |
| Open StaffRecords | Blocked | Blocked |

<img width="436" height="198" alt="Screenshot 2026-11-27 at 7 56 00 PM" src="https://github.com/user-attachments/assets/bb59e971-93e4-4737-aa95-b955c2d4e18d" />


*Maya could read the course file but could not save changes.*

<img width="552" height="255" alt="Screenshot 2026-11-27 at 8 01 25 PM" src="https://github.com/user-attachments/assets/9b1a6f22-4f19-4a9e-bfd8-5e5cfcaec85f" />


*Maya could not access the staff-only share.*

### Faculty — Elena Rivera

| Action | Expected | Observed |
|---|---|---|
| Read the course file | Allowed | Allowed |
| Edit and save the course file | Allowed | Allowed |
| Create Faculty-Test.txt in CourseMaterials | Allowed | Allowed |
| Open StaffRecords | Blocked | Blocked |

Added "Faculty update by Elena Rivera." to the course document
and verified the saved change.

<img width="777" height="462" alt="Screenshot 2026-11-27 at 8 00 24 PM" src="https://github.com/user-attachments/assets/a08d7325-41bc-4413-a453-d8dd522f6952" />


*Elena successfully updated the shared course document.*

### Staff — Priya Shah

| Action | Expected | Observed |
|---|---|---|
| Read the course file | Allowed | Allowed |
| Save changes to the course file | Blocked | Blocked |
| Create a file in CourseMaterials | Blocked | Blocked |
| Read the staff notes | Allowed | Allowed |
| Edit and save the staff notes | Allowed | Allowed |
| Create Staff-Test.txt in StaffRecords | Allowed | Allowed |

Added "Staff update by Priya Shah." to the staff notes and verified
that the update remained after saving and reopening the file.

<img width="903" height="549" alt="Screenshot 2026-11-27 at 8 10 24 PM" src="https://github.com/user-attachments/assets/318fd11f-8f93-4450-b2a7-c1bb53c632f7" />


*Priya successfully saved an update while signed in with her Staff account.*

<img width="1008" height="667" alt="Screenshot 2026-11-27 at 8 08 17 PM" src="https://github.com/user-attachments/assets/002c0476-d7f2-471b-aa02-ab462c8f9a6b" />


*Priya could create files in StaffRecords.*

## Results

The tested read, edit, and create operations matched the intended
access for one representative user from each university group.

Denied actions were expected permission-enforcement results,
not system faults.

## Next steps

Document troubleshooting examples and create a PowerShell script
that exports university account information to CSV.
