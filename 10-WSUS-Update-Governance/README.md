# WSUS Update Governance

[Architecture Overview](../README.md) | Previous: [Hyper-V & Replication](../09-Hyper-V-and-VM-Replication/README.md) | Next: [WDS Scope Note](../11-WDS-Deployment-Scope/README.md)

## Overview

Centralized patch management for Contoso Pharmaceuticals' Windows servers and clients was initiated on `Akinlawon-srv1` by deploying **Windows Server Update Services (WSUS)** with `.NET Framework 3.5` and IIS dependencies alongside the [`WSUS Policy Management`](../04-Group-Policy-and-Security-Baseline/README.md) GPO.

---

## 1. Install WSUS, `.NET Framework 3.5`, & IIS Role Services

- **Problem:** Unmanaged endpoints pulling patches directly from Microsoft consume redundant WAN bandwidth and prevent IT from staging or approving updates centrally.
- **Solution:** Installed WSUS (`WID Connectivity`, `WSUS Services`), `.NET Framework 3.5 Features`, and required IIS Web Server role services on `Akinlawon-srv1`.
- **Steps Taken:**

1. Selected **Windows Server Update Services** and added the `.NET Framework 3.5 Features` prerequisite.

![Selecting Windows Server Update Services role](screenshots/wsus-role-selection.png)
*Screenshot check:* Confirms WSUS selected in Server Manager on `Akinlawon-srv1.akinlawon.local`.

![Selecting .NET Framework 3.5 prerequisite features](screenshots/wsus-dotnet-feature.png)
*Screenshot check:* Confirms `.NET Framework 3.5 Features` checked alongside `.NET Framework 4.7` for WSUS compatibility.

2. Reviewed WSUS role services and IIS Web Server role services (`Default Document`, `Static Content`, `Dynamic Content Compression`, `Security`), then completed installation.

![Reviewing WSUS role services](screenshots/wsus-role-services.png)
*Screenshot check:* Shows WID Connectivity and WSUS Services selected inside the WSUS wizard.

![Reviewing IIS Web Server role services for WSUS](screenshots/wsus-iis-role-services.png)
*Screenshot check:* Confirms IIS Web Server role services selected to host WSUS update metadata and client check-ins.

![WSUS installation result requiring post-install configuration](screenshots/wsus-installation.png)
*Screenshot check:* Confirms binary installation succeeded with the expected post-installation configuration prompt.

---

## 2. Configure Upstream Source & Verify WSUS Console

- **Problem:** A newly installed WSUS instance has no update catalog or upstream sync relationship until configured in the WSUS Configuration Wizard.
- **Solution:** Selected **Microsoft Update** as the upstream server, bypassed proxy settings for direct NAT egress, started the upstream connection, and verified the `AKINLAWON-SRV1` Update Services dashboard loaded.
- **Steps Taken:**

1. Configured **Microsoft Update** as upstream source, reviewed proxy configuration, and initiated upstream connection.

![Selecting Microsoft Update as the WSUS upstream server](screenshots/wsus-upstream.png)
*Screenshot check:* Confirms `Synchronize from Microsoft Update` selected as the upstream catalog source.

![Reviewing WSUS proxy server configuration](screenshots/wsus-proxy-settings.png)
*Screenshot check:* Shows proxy server settings left unconfigured for direct NAT outbound connectivity.

![WSUS upstream server connection in progress](screenshots/wsus-upstream-connection.png)
*Screenshot check:* Captures the upstream server connection step in progress (full catalog sync not yet completed).

2. Launched **Update Services** (`wsus`) from Server Manager Tools and verified the `AKINLAWON-SRV1` console dashboard transitioned from loading to active status counters (`0` errors).

![Windows Server Update Services console loading on Akinlawon-srv1](screenshots/wsus-console.png)
*Screenshot check:* Shows `Update Services` connected to `AKINLAWON-SRV1` during initial console initialization (`Loading...`).

![Loaded WSUS dashboard showing Computer Status and Update Status counters](screenshots/wsus-console-dashboard.png)
*Screenshot check:* Confirms the `AKINLAWON-SRV1` WSUS dashboard loaded cleanly with `Computer Status` and `Update Status` summary counters (`0` errors, ready for catalog sync and computer target groups).

Next step: [WDS Scope Note](../11-WDS-Deployment-Scope/README.md)

[Back to project overview](../README.md)
