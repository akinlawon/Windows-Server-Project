# Server Core & Static IP Addressing

[Architecture Overview](../README.md) | Previous: [VMware Provisioning](../01-Virtualization-and-OS-Build/README.md) | Next: [Active Directory](../03-Active-Directory-Domain-Services/README.md)

## Overview

All three servers communicate on `192.168.106.0/24` behind gateway `192.168.106.2` and require static IPv4 bindings plus deterministic DNS configuration pointing to `192.168.106.140` before joining `akinlawon.local` or hosting iSCSI/Hyper-V roles.

| Server Hostname | IPv4 Address | Subnet Mask | Default Gateway | Preferred DNS | Configuration Method |
|---|---|---|---|---|---|
| `AKINLAWON-DC-CO` | `192.168.106.140` | `255.255.255.0` | `192.168.106.2` | `127.0.0.1` | `sconfig` (Server Core) |
| `Akinlawon-srv1` | `192.168.106.141` | `255.255.255.0` | `192.168.106.2` | `192.168.106.140` | IPv4 Adapter Properties |
| `akinlawon-srv2` | `192.168.106.142` | `255.255.255.0` | `192.168.106.2` | `192.168.106.140` | IPv4 Properties + `ipconfig /all` |

---

## 1. Server Core Hostname & Static Network Configuration (`AKINLAWON-DC-CO`)

- **Problem:** On first boot, the Server Core VM receives a random computer name (`WIN-SD6SAQ1FFM3`) in `WORKGROUP` and a dynamic DHCP address (`192.168.106.148`), which causes unpredictable DNS records and triggers an `Install-ADDSForest` static-IP warning.
- **Solution:** Used Server Core's `sconfig` menu to rename the host and bind static IP `192.168.106.140/24` with gateway `192.168.106.2` and loopback DNS `127.0.0.1`.
- **Steps Taken:**

1. Selected Option `2` (**Computer Name**) in `sconfig` to replace `WIN-SD6SAQ1FFM3` with `Akinlawon-DC-Core` (which Windows truncated to the 15-character NetBIOS limit `AKINLAWON-DC-CO`).

![Renaming the Server Core domain controller via sconfig](screenshots/server-core-rename.png)
*Screenshot check:* Shows `sconfig` Option `2` renaming the Server Core node from `WIN-SD6SAQ1FFM3` to `Akinlawon-DC-Core`.

2. Opened Option `8` (**Network Settings**) → `1` (**Set Network Adapter Address**), changed `DHCP enabled` from `True` to `False`, and applied static IP `192.168.106.140`, mask `255.255.255.0`, and gateway `192.168.106.2` while preserving `Preferred DNS Server: 127.0.0.1`.

![Static IPv4 assignment on Server Core](screenshots/server-core-network.png)
*Screenshot check:* Confirms NIC transition from DHCP (`192.168.106.148`, `DHCP enabled: True`) to static `192.168.106.140` (`DHCP enabled: False`) with gateway `192.168.106.2` and loopback DNS `127.0.0.1`.

> **Operational lesson:** Because static IP assignment occurred after `Install-ADDSForest`, AD DS promotion logged a dynamic-IP warning. [`Deploy-DomainController.ps1`](../scripts/Deploy-DomainController.ps1) reverses this sequence so static IPv4 is configured beforehand.

---

## 2. Member Server Static Addressing & TCP/IP Verification (`Akinlawon-srv1` & `akinlawon-srv2`)

- **Problem:** Without static IPv4 addresses and an explicit DNS pointer to `192.168.106.140`, member servers fail `_ldap._tcp.dc._msdcs` SRV lookups during domain join and risk IP drift across DHCP/iSCSI endpoints.
- **Solution:** Assigned static IPv4 addresses (`192.168.106.141` and `192.168.106.142`) with preferred DNS `192.168.106.140` on both Desktop Experience hosts, then validated `akinlawon-srv2`'s active network stack and MAC address via `ipconfig /all`.
- **Steps Taken:**

1. On `Akinlawon-srv1`, configured `Ethernet0` IPv4 properties with IP `192.168.106.141`, mask `255.255.255.0`, gateway `192.168.106.2`, and Preferred DNS `192.168.106.140`.

![Static IPv4 and DNS properties on Akinlawon-srv1](screenshots/server1-ipv4.png)
*Screenshot check:* Shows `Ethernet0` IPv4 Properties on `Akinlawon-srv1` set to `192.168.106.141/24`, gateway `192.168.106.2`, and DNS `192.168.106.140`.

2. On `akinlawon-srv2`, applied matching static settings with IP `192.168.106.142` and Preferred DNS `192.168.106.140`.

![Static IPv4 and DNS properties on akinlawon-srv2](screenshots/server2-ipv4.png)
*Screenshot check:* Shows `Ethernet0` IPv4 Properties on `akinlawon-srv2` set to `192.168.106.142/24`, gateway `192.168.106.2`, and DNS `192.168.106.140`.

3. Executed `ipconfig /all` in PowerShell on `akinlawon-srv2` to verify `Host Name: akinlawon-srv2`, `Primary Dns Suffix: akinlawon.local`, `DHCP Enabled: No`, `IPv4 Address: 192.168.106.142(Preferred)`, `DNS Servers: 192.168.106.140`, and `Physical Address: 00-0C-29-4E-07-C7` (used later for DHCP reservation `PC1`).

![ipconfig /all verification on akinlawon-srv2](screenshots/srv2-ipconfig-all.png)
*Screenshot check:* Proves full TCP/IP alignment post-domain join on `akinlawon-srv2` and exposes exact MAC address `00-0C-29-4E-07-C7`.

Next step: [Active Directory Domain Services](../03-Active-Directory-Domain-Services/README.md)

[Back to project overview](../README.md)
