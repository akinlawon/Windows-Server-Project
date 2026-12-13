# DNS & External Forwarding

[Architecture Overview](../README.md) | Previous: [Multi-Site DHCP](../05-Multi-Site-DHCP-Services/README.md) | Next: [Storage Spaces](../07-Storage-Spaces/README.md)

## Overview

`AKINLAWON-DC-CO` (`192.168.106.140`) serves AD-integrated `akinlawon.local` DNS zones internally while forwarding external queries outside the private lab domain.

---

## Configure External DNS Forwarder (`8.8.8.8`)

- **Problem:** Isolated AD DNS servers without explicit external forwarders rely solely on root hints or host NAT resolvers, risking slow or failed external name resolution for updates and external services.
- **Solution:** Verified the `DNS` feature installation on `AKINLAWON-DC-CO`, added `8.8.8.8` via `Add-DnsServerForwarder`, and validated the active forwarder list with `Get-DnsServerForwarder`.
- **Steps Taken:**

1. Verified `Install-WindowsFeature DNS -IncludeManagementTools` returned `NoChangeNeeded` (already installed during `Install-ADDSForest`).
2. Ran `Add-DnsServerForwarder -IPAddress 8.8.8.8` and confirmed the forwarder table via `Get-DnsServerForwarder`.

![Configuring and verifying DNS forwarders in PowerShell](screenshots/dns-forwarder.png)
*Screenshot check:* Confirms `DNS` role state (`True | No | NoChangeNeeded`) and `Get-DnsServerForwarder` returning `IPAddress: {8.8.8.8, 192.168.106.2}`, `Timeout(s): 3`, `EnableReordering: True`, and `UseRootHint: True`.

```powershell
Install-WindowsFeature DNS -IncludeManagementTools
Add-DnsServerForwarder -IPAddress 8.8.8.8
Get-DnsServerForwarder
```

Next step: [Storage Spaces](../07-Storage-Spaces/README.md)

[Back to project overview](../README.md)
