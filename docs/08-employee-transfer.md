# Employee Transfer and Access Changes

## Goal

Simulate an employee transferring to a new role by granting the
required access and removing permissions associated with the old role.

## Scenario

Alex Morgan transfers from Orientation Assistant to Advising Assistant
within Student Services at the fictional Alderbrook University.

Alex needs access to Advising documents and must lose Orientation access.
Human Resources and Finance must remain restricted.

## Environment

- Domain controller and file server: AU-DC01
- Client workstation: AU-PC01
- Domain: ad.alderbrook.test
- Employee account: ALDERBROOK\alex.morgan

## Access Before and After Transfer

| Resource | Before transfer | After transfer |
|---|---|---|
| Orientation | Modify | No access |
| Advising | No access | Modify |
| HumanResources | No access | No access |
| Finance | No access | No access |

## Preparing Advising Access

Created Advising-Modify as a Global Security group in the Groups OU.

On the following folder, added an explicit Allow entry for
Advising-Modify with Modify permission:

```text
C:\AlderbrookShares\Departments\StudentServices\Advising
```

Configured the permission to apply to this folder, subfolders, and files.

The resulting NTFS permissions were:

| Principal | Permission | Source |
|---|---|---|
| Advising-Modify | Modify | Explicit |
| SYSTEM | Full control | Inherited |
| Administrators | Full control | Inherited |


<img width="765" height="522" alt="Screenshot 2026-12-10 at 7 49 09 PM" src="https://github.com/user-attachments/assets/342a724d-b550-4e4c-8536-759dc32981f4" />


## Updating Share Permissions

Added Advising-Modify to the existing Departments share with Change
and Read permissions.

The share remained:

```text
\\AU-DC01\Departments
```

| Principal | Share permission |
|---|---|
| Administrators | Full Control |
| Orientation-Modify | Change and Read |
| Advising-Modify | Change and Read |

Retained Orientation-Modify's share and NTFS permissions so the group
could continue serving other orientation employees.

Alex's old access was removed through group membership changes.

## Updating Alex's Account

In Active Directory Users and Computers:

1. Removed Alex from Orientation-Modify.
2. Added Alex to Advising-Modify.
3. Updated the job title to Advising Assistant.
4. Kept the department as Student Services.
5. Updated the account description to reflect the transfer.
6. Kept the account in the Staff OU.

Alex's final group memberships were:

- Domain Users
- Advising-Modify

The existing account and password were retained.

<img width="412" height="538" alt="Screenshot 2026-12-10 at 7 56 46 PM" src="https://github.com/user-attachments/assets/a19513f2-c3d2-4de0-9d9b-ad5255aa6ce4" />


## Testing the New Role

Signed in to AU-PC01 as ALDERBROOK\alex.morgan to obtain a new
sign-in session reflecting the updated group memberships.

Opened Advising using its full network path:

```text
\\AU-DC01\Departments\StudentServices\Advising
```

Opened Advising-Welcome.txt, added the following line, and saved:

```text
Access verified by Alex Morgan.
```

Created Alex-Transfer-Test.txt in the same folder.

<img width="787" height="429" alt="Screenshot 2026-12-10 at 7 59 05 PM" src="https://github.com/user-attachments/assets/bb46d13b-7674-4292-a1e3-91dd0bdfbd0c" />

<img width="830" height="482" alt="Screenshot 2026-12-10 at 7 59 36 PM" src="https://github.com/user-attachments/assets/b637636a-9149-417c-8831-0c457a9d8942" />


## Test Results

| Test | Expected result | Actual result |
|---|---|---|
| Open Advising | Allowed | Allowed |
| Read Advising-Welcome.txt | Allowed | Allowed |
| Edit and save Advising-Welcome.txt | Allowed | Allowed |
| Create Alex-Transfer-Test.txt | Allowed | Allowed |
| Open Orientation | Denied | Denied |
| Open HumanResources | Denied | Denied |
| Open Finance | Denied | Denied |
| Browse Departments | Denied | Denied |
| Browse StudentServices | Denied | Denied |

The parent-folder browsing restrictions were expected. Alex could
reach Advising directly using its full path without permission to
list the parent folders.

<img width="564" height="328" alt="Screenshot 2026-12-10 at 8 00 51 PM" src="https://github.com/user-attachments/assets/33e39fb4-1fc9-4786-ab8e-e0ab370fa48f" />


<img width="548" height="312" alt="Screenshot 2026-12-10 at 8 01 17 PM" src="https://github.com/user-attachments/assets/a178b69c-1400-4889-9ef6-fabf9b7f5a00" />


## Outcome

Successfully transferred Alex's access from Orientation to Advising.

Verified that Alex could work with Advising documents while access
to the previous role's folder was removed. Unrelated departments
remained restricted.

## Next Step

Simulate Alex's offboarding by disabling the account, removing
resource-access memberships, and verifying the resulting restrictions.
