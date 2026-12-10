# Employee Onboarding and Subfolder Access

## Goal

Simulate onboarding a fictional employee and grant access only to
the subfolder required for their role.

## Scenario

Alex Morgan joins Alderbrook University as an Orientation Assistant
in Student Services.

Alex needs to read, create, and edit orientation documents without
access to Advising, Human Resources, or Finance.

## Environment

- Domain controller and file server: AU-DC01
- Client workstation: AU-PC01
- Domain: ad.alderbrook.test
- Administrative tool: Active Directory Users and Computers

## Account Setup

Created the following domain user:

| Setting | Value |
|---|---|
| Name | Alex Morgan |
| Username | alex.morgan |
| User OU | Alderbrook University / Staff |
| Job title | Orientation Assistant |
| Department | Student Services |
| Company | Alderbrook University |

Configured a temporary password with a required change at first sign-in.

Created Orientation-Modify as a Global Security group and added Alex.

Alex's group memberships were:

- Domain Users
- Orientation-Modify

Alex was not added to the existing Staff security group because that
group grants access to resources outside the Orientation role.

The Staff OU organizes the account; group membership grants resource
access.

<img width="402" height="351" alt="Screenshot 2026-12-10 at 8 45 59 AM" src="https://github.com/user-attachments/assets/e47332c5-f461-4f5c-96f8-3650b4383bd1" />


## Folder Structure

Created a separate Departments folder under C:\AlderbrookShares.

| Local path under Departments | Purpose |
|---|---|
| StudentServices\Orientation | Orientation team documents |
| StudentServices\Advising | Restricted advising resources |
| HumanResources | Restricted HR resources |
| Finance | Restricted finance resources |

## NTFS Permissions

Disabled inheritance on Departments, converted inherited entries to
explicit entries, and removed broad access entries.

Retained these permissions on Departments:

| Principal | Permission | Applies to |
|---|---|---|
| SYSTEM | Full control | This folder, subfolders and files |
| Administrators | Full control | This folder, subfolders and files |

Created the subfolders after securing Departments so they inherited
the restricted permissions.

Added the following explicit permission to Orientation:

| Principal | Permission | Applies to |
|---|---|---|
| Orientation-Modify | Modify | This folder, subfolders and files |

SYSTEM and Administrators retained inherited Full control on Orientation.

No Deny entries were required. Alex received access through the
security group rather than a permission assigned directly to the user.

<img width="763" height="518" alt="Screenshot 2026-12-10 at 8 52 04 AM" src="https://github.com/user-attachments/assets/26dd3d49-b840-4783-b910-3a4a9a717279" />


<img width="766" height="518" alt="Screenshot 2026-12-10 at 9 00 08 AM" src="https://github.com/user-attachments/assets/fd3fa92f-2fb0-4b48-b3cf-3efb7eb6b32a" />


## Share Permissions

Shared Departments using this network path:

```text
\\AU-DC01\Departments
```

Configured:

| Principal | Share permission |
|---|---|
| Administrators | Full Control |
| Orientation-Modify | Change and Read |

Removed Everyone from the share permissions.

Share permissions allow the network connection, while NTFS permissions
restrict which subfolders Alex can access.

<img width="362" height="447" alt="Screenshot 2026-12-10 at 9 03 18 AM" src="https://github.com/user-attachments/assets/34e37894-0dfb-40b8-b038-fa3fa5c6086f" />


## Access Testing

Signed in to AU-PC01 as ALDERBROOK\alex.morgan.

Opened Orientation using its full network path:

```text
\\AU-DC01\Departments\StudentServices\Orientation
```

| Test | Expected result | Actual result |
|---|---|---|
| Open Orientation | Allowed | Allowed |
| Read Orientation-Welcome.txt | Allowed | Allowed |
| Edit and save Orientation-Welcome.txt | Allowed | Allowed |
| Create Alex-Onboarding-Test.txt | Allowed | Allowed |
| Open Advising | Denied | Denied |
| Open HumanResources | Denied | Denied |
| Open Finance | Denied | Denied |
| Browse Departments | Denied | Denied |
| Browse StudentServices | Denied | Denied |

Added and saved the following line in Orientation-Welcome.txt:

```text
Onboarding access verified by Alex Morgan.
```

Alex could access Orientation directly without permission to list the
parent folders. The parent-folder access denials were expected.

<img width="793" height="355" alt="Screenshot 2026-12-10 at 9 19 55 AM" src="https://github.com/user-attachments/assets/3080f56b-1c35-4b6e-9d0e-dd3af1d83f82" />


<img width="843" height="685" alt="Screenshot 2026-12-10 at 9 20 52 AM" src="https://github.com/user-attachments/assets/c4ec8100-1e7c-4d7f-ba0d-670c43ba0761" />


<img width="517" height="332" alt="Screenshot 2026-12-10 at 9 15 16 AM" src="https://github.com/user-attachments/assets/19f60cfc-a2db-4e8a-ab8f-6a86d837be4d" />


<img width="511" height="306" alt="Screenshot 2026-12-10 at 9 15 51 AM" src="https://github.com/user-attachments/assets/d0b624c3-6ed9-40e3-9174-6eea2b8c1ec6" />

<img width="552" height="320" alt="Screenshot 2026-12-10 at 9 17 28 AM" src="https://github.com/user-attachments/assets/c2b2bcb2-ac34-4210-953d-e91f18a3c613" />

<img width="546" height="314" alt="Screenshot 2026-12-10 at 9 18 48 AM" src="https://github.com/user-attachments/assets/1a5314e2-7380-4ce2-b15b-bd59738a8733" />




## Outcome

Successfully onboarded Alex with access limited to the required
department subfolder.

Verified both permitted actions and denied access while signed in
as the employee.

## Next Steps

- Transfer Alex to Advising and remove Orientation access.
- Offboard Alex and verify access removal.
