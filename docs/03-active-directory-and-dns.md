# 03 — Network Configuration, Active Directory, and DNS

## Goal

Give the server a fixed IP address and create an Active Directory
domain for Alderbrook University.

## Network configuration

Inspected UTM's Shared Network settings and configured:

| UTM setting | Value |
|---|---|
| Guest network | 192.168.64.0/24 |
| DHCP Start | 192.168.64.1 |
| DHCP End | 192.168.64.100 |

Assigned the server a static IPv4 address outside the configured
automatic address range.

| Windows setting | Value |
|---|---|
| Server name | AU-DC01 |
| IPv4 address | 192.168.64.200 |
| Subnet mask | 255.255.255.0 |
| Default gateway | 192.168.64.1 |
| Temporary DNS server before promotion | 192.168.64.1 |

Ran `ipconfig /all` to verify the configuration.

<img width="868" height="310" alt="Screenshot 2026-11-24 at 10 00 29 AM" src="https://github.com/user-attachments/assets/530cf99c-148e-406e-adab-3bd5ab645263" />


*Verified the static IPv4 address before domain-controller promotion.
DNS temporarily pointed to the virtual gateway.*

## Installing Active Directory

1. Opened Server Manager → Manage → Add Roles and Features.
2. Selected Role-based or feature-based installation.
3. Selected AU-DC01 as the destination server.
4. Installed Active Directory Domain Services, including management tools.
5. Selected Promote this server to a domain controller.

## Creating the university domain

Selected Add a new forest and configured:

| Setting | Value |
|---|---|
| Domain name | ad.alderbrook.test |
| NetBIOS domain name | ALDERBROOK |
| Forest functional level | Windows Server 2016 |
| Domain functional level | Windows Server 2016 |
| DNS server | Enabled |
| Global Catalog | Enabled |
| Read-only domain controller | Disabled |
| DNS delegation | Not configured |

Created a Directory Services Restore Mode recovery password and
stored it privately.

Kept the default database, log, and SYSVOL paths.
All prerequisite checks passed. Completed promotion, allowed the
server to restart, and signed in to the new domain.

## DNS delegation warning

The wizard warned that it could not create a DNS delegation because
the authoritative parent zone could not be found.

No parent DNS zone was configured for this standalone lab.
Left DNS delegation unchecked; lab clients will query AU-DC01 directly.

## Verification

### 1. Domain identity and server address

Ran:

```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName
Resolve-DnsName AU-DC01.ad.alderbrook.test -Server 192.168.64.200
```

Confirmed the domain name, short domain name, and server address.

<img width="938" height="345" alt="Screenshot 2026-11-24 at 4 34 34 PM" src="https://github.com/user-attachments/assets/375f9dfd-a809-4c45-b6b2-f68bdc461bd6" />


*Confirmed the domain ad.alderbrook.test, NetBIOS name ALDERBROOK,
and server IPv4 address 192.168.64.200.*

### 2. Domain-controller discovery

Ran:

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.ad.alderbrook.test -Type SRV -Server 192.168.64.200
```

The response identified AU-DC01 as a domain controller and included
its IPv4 address.

<img width="940" height="425" alt="Screenshot 2026-11-24 at 4 32 18 PM" src="https://github.com/user-attachments/assets/ac5b1bd4-6fb3-4f20-97b1-10d490841d75" />


*Verified that DNS advertises AU-DC01 as a domain controller at
192.168.64.200.*

### 3. DNS client settings and external name resolution

Ran:

```powershell
Get-DnsClientServerAddress -InterfaceAlias Ethernet
Resolve-DnsName microsoft.com -Server 192.168.64.200
```

The server's DNS client addresses were 127.0.0.1 and ::1.
These loopback addresses point to the server itself.

The external lookup returned IPv4 and IPv6 addresses successfully.

<img width="907" height="331" alt="Screenshot 2026-11-24 at 4 38 00 PM" src="https://github.com/user-attachments/assets/26a4acc3-d58c-422c-be4d-7bd626d02a2b" />


*Confirmed that AU-DC01 uses its own DNS service and that its DNS
service resolves external names.*


## Next steps

Create organizational units, fictional university users, and
security groups.
