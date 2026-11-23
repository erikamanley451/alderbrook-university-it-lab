# 02 — Windows Installation and Initial Checks

## Goal

Install Windows Server, set its computer name, and verify basic
network connectivity before configuring Active Directory.

## What I did

1. Booted the VM from the Windows Server 2022 evaluation ISO.
2. Selected the Desktop Experience installation option to use
   graphical administration tools.
3. Selected Custom installation for a fresh installation on the
   VM's virtual disk.
4. Created a password for the built-in Administrator account.
5. Signed in and opened Server Manager.
6. Renamed the Windows computer to AU-DC01 and restarted it.
7. Left the computer in WORKGROUP because the university domain
   has not been created yet.

## Installation verification

Successfully signed in as Administrator and opened Server Manager.

<img width="820" height="678" alt="ServerManagerScreenshot" src="https://github.com/user-attachments/assets/fad96e64-128e-404d-96c3-c7e821b9bacd" />

*Server Manager after the initial Windows Server installation,
before configuring Active Directory and DNS.*


## Network checks

Ran these commands in Windows PowerShell:

```powershell
ipconfig /all
Resolve-DnsName microsoft.com
Test-NetConnection www.microsoft.com -Port 443
```

### Observed network configuration

| Setting | Value |
|---|---|
| Address assignment | Automatic, using DHCP |
| IPv4 address | 192.168.64.2 |
| Subnet mask | 255.255.255.0 |
| Default gateway | 192.168.64.1 |
| DNS server | 192.168.64.1 |

These are the initial settings. The DHCP-assigned address may change.

### Results

- DNS resolution succeeded and returned IP addresses for microsoft.com.
- The TCP connection test returned TcpTestSucceeded: True.
- This confirmed outbound connectivity to the tested destination
  on port 443, which is used for HTTPS.

## Issue encountered and resolution

Windows Setup stopped with the message:
"Windows cannot find the Microsoft Software License Terms."

I cleared the UTM guest-tools ISO from the VM's virtual CD/DVD
drive, leaving the Windows Server installation ISO attached,
then restarted installation.

Installation completed successfully on the next attempt.

## What I learned

- The VM's name in UTM and the computer name inside Windows are
  separate settings.
- DHCP assigns network settings automatically.
- DNS translates names into IP addresses.
- A successful DNS lookup and a successful TCP connection test
  verify different parts of network connectivity.

## Next steps

Inspect UTM's network configuration, plan a fixed server IP address,
and configure Active Directory and DNS.
