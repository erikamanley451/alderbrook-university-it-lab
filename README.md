# Alderbrook University IT Administration Lab

## Overview
I am building an IT administration lab for Alderbrook University,
a fictional university, to practice system administration.

The lab will simulate managing university accounts, controlling
access to resources, and troubleshooting common IT problems.

## Environment
- Platform: UTM on an Apple silicon Mac
- Method: x86_64 emulation
- Server VM: AU-DC01
- Operating system: Windows Server 2022 Evaluation
- VM resources: 4 GB RAM, 80 GiB virtual disk

## Current progress
- [x] Installed UTM
- [x] Downloaded the Windows Server installation ISO
- [x] Created the server VM
- [x] Installed Windows Server
- [x] Configured Active Directory and DNS
- [x] Created fictional university users and groups
- [x] Configured and tested folder permissions
- [x] Completed a PowerShell automation task
- [x] Simulated employee onboarding and verified subfolder-only access
- [x] Simulated an employee transfer and verified access changes
- [x] Simulated employee offboarding and verified domain sign-in was blocked
- [x] Configured file access auditing and verified successful and denied activity
- [x] Automated Staff group membership monitoring with scheduled alerts and duplicate handling


## Documentation
- [VM setup](docs/01-vm-setup.md)
- [Windows installation and initial checks](docs/02-windows-installation.md)
- [Network configuration, Active Directory, and DNS](docs/03-active-directory-and-dns.md)
- [University users and security groups](docs/04-users-and-groups.md)
- [Shared folder permissions and access testing](docs/05-folder-permissions.md)
- [PowerShell automation and user reporting](docs/06-powershell-automation.md)
- [Employee onboarding and subfolder access](docs/07-employee-onboarding.md)
- [Employee transfer and access changes](docs/08-employee-transfer.md)
- [Employee offboarding and access removal](docs/09-employee-offboarding.md)
- [File access auditing and Security log analysis](docs/10-file-access-auditing.md)
- [Automated Staff group membership alerts](docs/11-group-membership-alerts.md)

## Scope
This is a personal learning lab using fictional information.
It is not a production university environment.
