# Employee Offboarding and Access Removal

## Goal

Simulate an employee leaving the university by disabling their account,
removing role-based access, closing remaining file-sharing sessions,
and verifying that new sign-in attempts are blocked.

## Scenario

Alex Morgan leaves the fictional Alderbrook University after working
as an Advising Assistant in Student Services.

The account is retained in a disabled state rather than deleted.

## Environment

- Domain controller and file server: AU-DC01
- Client workstation: AU-PC01
- Domain: ad.alderbrook.test
- Employee account: ALDERBROOK\alex.morgan

## Disabling the Account

In Active Directory Users and Computers, located Alex's account
in the Staff OU and selected Disable Account.

Verified the account status using PowerShell on AU-DC01:

```powershell
Get-ADUser -Identity alex.morgan |
    Select-Object Name, SamAccountName, Enabled
```

The result showed:

```text
Name         SamAccountName Enabled
----         -------------- -------
Alex Morgan  alex.morgan      False
```

<img width="553" height="107" alt="Screenshot 2026-12-10 at 8 25 06 PM" src="https://github.com/user-attachments/assets/0e0523a8-513b-4e39-aa2c-8d8e41314e54" />


## Removing Resource Access

Removed Alex from the Advising-Modify security group.

Orientation-Modify membership had already been removed during
the previous transfer exercise.

Only Domain Users remained as Alex's primary group. This group
was not granted access to the Departments folder structure.

Retained the access groups and their folder permissions so they
could continue serving other employees.

<img width="409" height="537" alt="Screenshot 2026-12-10 at 8 26 08 PM" src="https://github.com/user-attachments/assets/3ff8ebc0-33db-4003-bb7f-90118a70dd08" />


## Closing File-Sharing Sessions

Checked for Alex's existing SMB sessions on AU-DC01:

```powershell
Get-SmbSession |
    Where-Object { $_.ClientUserName -eq 'ALDERBROOK\alex.morgan' } |
    Select-Object SessionId, ClientComputerName, ClientUserName, NumOpens
```

Found a remaining session from AU-PC01.
The session showed NumOpens = 0, indicating no open files.

Closed the identified session:

```powershell
Close-SmbSession -SessionId []
```

Reran the session query to verify that no matching sessions remained.

## Organizing the Disabled Account

Created a Disabled Users OU under Alderbrook University.

Moved Alex's account from Staff to Disabled Users and updated
the description to:

```text
Offboarded — account disabled and resource-access memberships removed
```

<img width="803" height="552" alt="Screenshot 2026-12-10 at 8 33 02 PM" src="https://github.com/user-attachments/assets/71470d0e-d36c-4022-a4f1-f70bb066bb7d" />


## Verifying Windows Sign-In Is Blocked

Signed Alex out of AU-PC01 and attempted a new sign-in using:

```text
ALDERBROOK\alex.morgan
```

Kept AU-DC01 running and available during the test.

Windows rejected the sign-in with:

```text
Your account has been disabled. Please see your system administrator.
```

<img width="651" height="522" alt="Screenshot 2026-12-10 at 8 38 21 PM" src="https://github.com/user-attachments/assets/d39e7d07-1664-4898-a638-ddb55627b26b" />


## Results

| Check | Expected result | Actual result |
|---|---|---|
| Account enabled status | False | False |
| Advising-Modify membership | Removed | Removed |
| Orientation-Modify membership | Absent | Absent |
| Account location | Disabled Users OU | Disabled Users OU |
| Remaining Alex SMB sessions after cleanup | None | None |
| New Windows domain sign-in | Denied | Denied |


## Outcome

Completed the offboarding exercise by disabling Alex's account,
removing role-based memberships, closing the remaining SMB session,
and verifying that a new Windows domain sign-in was blocked.

Retained the account rather than deleting it. 
