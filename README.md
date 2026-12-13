# Windows Server 2019 Multi-Site Infrastructure

End-to-end Windows Server 2019 infrastructure deployment modeled for **Contoso Pharmaceuticals**, a medical research enterprise operating headquarters and regional offices across **Toronto** and **Montreal** with strict data-privacy and availability requirements.

Across a three-node VMware Workstation environment (`akinlawon.local`), this project implements a **Server Core** Active Directory domain controller and two **Desktop Experience** infrastructure servers covering identity, Group Policy, multi-site DHCP, DNS forwarding, Storage Spaces, iSCSI SAN storage, Hyper-V VM replication, and centralized Windows Update governance.

---

## Architecture & Topology

```mermaid
flowchart LR
    subgraph DC["AKINLAWON-DC-CO (Server Core)<br/>192.168.106.140/24"]
        AD["AD DS Forest<br/>akinlawon.local"]
        DNS["DNS Server<br/>Forwarders: 8.8.8.8, 192.168.106.2"]
        GPO["Default Domain Policy (30d Max Age)<br/>WSUS Policy Management GPO"]
    end

    subgraph SRV1["Akinlawon-srv1 (Desktop Experience)<br/>192.168.106.141/24"]
        DHCP["DHCP Server<br/>4 Site Scopes + Superscope + Multicast"]
        SP["Storage Spaces<br/>AkinlawonPool -> AkinlawonVD (E:)"]
        ISCSIT["iSCSI Target Server<br/>akinlawontarget (10 GB VHDX)"]
        HVP["Hyper-V Primary<br/>Akinlawon-VM"]
        WSUS["WSUS + IIS<br/>Upstream: Microsoft Update"]
    end

    subgraph SRV2["akinlawon-srv2 (Desktop Experience)<br/>192.168.106.142/24"]
        ISCSII["iSCSI Initiator<br/>Mounted Volume (E:)"]
        HVR["Hyper-V Replica<br/>HTTP/80 Kerberos (C:\ReplicaStorage)"]
    end

    SRV1 -- "AD Join & DNS Lookup" --> DC
    SRV2 -- "AD Join & DNS Lookup" --> DC
    ISCSIT -- "iSCSI TCP/3260 (IQN-scoped)" --> ISCSII
    HVP -- "Async VM Replication (300s)" --> HVR
```

### Server Inventory

| VMware VM Name | Guest Hostname | OS Edition | IPv4 / Subnet | Gateway / DNS | Assigned Roles & Services |
|---|---|---|---|---|---|
| `AKINLAWON-DC-CO` | `AKINLAWON-DC-CO` | Windows Server 2019 Datacenter (Server Core) | `192.168.106.140/24` | GW `192.168.106.2`<br/>DNS `127.0.0.1` | Active Directory Domain Services, DNS Server, Domain Password Policy, Group Policy |
| `Akinlawon-srv1` | `Akinlawon-srv1` | Windows Server 2019 Datacenter (Desktop Experience) | `192.168.106.141/24` | GW `192.168.106.2`<br/>DNS `192.168.106.140` | DHCP Server, Storage Spaces (`AkinlawonPool`), iSCSI Target (`akinlawontarget`), Hyper-V Primary, WSUS |
| `akinlawon-srv2` | `akinlawon-srv2` | Windows Server 2019 Datacenter (Desktop Experience) | `192.168.106.142/24` | GW `192.168.106.2`<br/>DNS `192.168.106.140` | iSCSI Initiator (`E:\` NTFS volume), Hyper-V Replica Target, DHCP Reservation (`PC1` MAC `00-0C-29-4E-07-C7`) |

---

## Engineering Highlights

- **Minimal-footprint domain controller:** Deployed AD DS and DNS on **Server Core** via PowerShell (`Install-WindowsFeature`, `Install-ADDSForest`) to minimize attack surface and patching overhead.
- **Multi-site IP addressing design:** Configured four `/24` IPv4 DHCP scopes (`TorontoLab`, `TorontoOffice`, `MontrealLab`, `MontrealOffice`), grouped Montreal subnets under `Akinlawon-Superscope`, added `Akinlawon Multicast Scope` (`239.1.1.0/24`), and bound a MAC reservation (`PC1` at `192.168.20.22`).
- **Storage virtualization & SAN presentation:** Pooled two 10 GB virtual disks into `AkinlawonPool` (`AkinlawonVD`, 16 GB NTFS `E:\`) on `Akinlawon-srv1`, then carved a 10 GB iSCSI VHDX (`akinlawontarget`) restricted to `akinlawon-srv2`'s IQN and mounted it online in Disk Management.
- **Hyper-V disaster recovery:** Configured Kerberos-authenticated Hyper-V Replica between `Akinlawon-srv1` and `akinlawon-srv2` via PowerShell (`Set-VMReplicationServer`, `Enable-VMReplication`) and verified `Replicating` / `Normal` health for `Akinlawon-VM`.
- **Transparent root-cause & scope reporting:** Documented real deployment issues encountered—such as the `Install-ADDSForest` static-IP warning (resolved by scripting static IP configuration pre-promotion) and DHCP Error `20079`. 

---

## Infrastructure Modules

| # | Module | Scope & Key Deliverables | Verification State |
|---|---|---|---|
| 01 | [VMware Provisioning & OS Build](01-Virtualization-and-OS-Build/README.md) | 3 VMware Workstation VMs (2 vCPU, 2 GB RAM, 60 GB NVMe/SCSI, NAT) running Server Core and Desktop Experience | Verified via VMware summaries & OS setup |
| 02 | [Server Core & IP Addressing](02-Server-Core-and-IP-Addressing/README.md) | Static IPv4, gateway, DNS client configuration, and hostname alignment via `sconfig` and adapter properties | Verified via `sconfig` & `ipconfig /all` |
| 03 | [Active Directory Domain Services](03-Active-Directory-Domain-Services/README.md) | `akinlawon.local` forest creation via PowerShell and member server domain joins | Verified via `Install-ADDSForest` & System Properties |
| 04 | [Group Policy & Security Baseline](04-Group-Policy-and-Security-Baseline/README.md) | 30-day maximum password age (`Set-ADDefaultDomainPasswordPolicy`) and `WSUS Policy Management` GPO | Verified via `Get-ADDefaultDomainPasswordPolicy` & GPMC |
| 05 | [Multi-Site DHCP Services](05-Multi-Site-DHCP-Services/README.md) | 4 site scopes, `Akinlawon-Superscope`, multicast scope, options (`003`, `006`, `015`), and `PC1` reservation | Scopes active; Error `20079` noted on AD authorization |
| 06 | [DNS & External Forwarding](06-DNS-and-External-Forwarding/README.md) | AD-integrated DNS on `192.168.106.140` with external forwarding to `8.8.8.8` | Verified via `Get-DnsServerForwarder` |
| 07 | [Storage Spaces](07-Storage-Spaces/README.md) | `AkinlawonPool` (2 × 10 GB disks), `AkinlawonVD` (Simple/Fixed), and 16 GB NTFS volume (`E:\`) | Verified in Server Manager Storage Pools |
| 08 | [iSCSI Target & Initiator](08-iSCSI-Target-and-Initiator/README.md) | `E:\iSCSIVirtualDisks\Akinlawon.vhdx` (`10 GB`), IQN-restricted target, initiator mount, and NTFS format | Verified via Initiator & `akinlawon-srv2` Disk Management |
| 09 | [Hyper-V & VM Replication](09-Hyper-V-and-VM-Replication/README.md) | `Akinlawon-VM` provisioning, firewall listener rule, and Kerberos replication across member servers | Verified via `Get-VMReplication` (`Replicating` / `Normal`) |
| 10 | [WSUS Update Governance](10-WSUS-Update-Governance/README.md) | WSUS + IIS role installation, Microsoft Update upstream selection, and console initialization | Role installed; initial sync not completed |
| 11 | [WDS Deployment Scope Note](11-WDS-Deployment-Scope/README.md) | Documents project objective variance between planned WDS deployment and executed WSUS/GPO update controls | Gap documented; no WDS configuration claimed |

---

## Reproducible PowerShell Automation (`scripts/`)

To bridge GUI administration with repeatable infrastructure-as-code practices, the [`scripts/`](scripts/README.md) directory provides parameterized PowerShell scripts (with `SupportsShouldProcess` / `-WhatIf` support) covering deployment and health verification:

| Script | Purpose |
|---|---|
| [`Deploy-DomainController.ps1`](scripts/Deploy-DomainController.ps1) | Configures static IPv4/DNS *prior* to AD DS installation (avoiding the pre-promotion warning), promotes `akinlawon.local`, and adds DNS forwarders. |
| [`New-MultiSiteDhcpScopes.ps1`](scripts/New-MultiSiteDhcpScopes.ps1) | Idempotently provisions all four Toronto/Montreal scopes, `Akinlawon-Superscope`, multicast scope, scope options, and `PC1` reservation, plus `Get-DhcpServerInDC` check. |
| [`Enable-HyperVReplica.ps1`](scripts/Enable-HyperVReplica.ps1) | Configures the Hyper-V Replica firewall rule, replica server settings, and primary VM replication with status verification. |
| [`Get-InfraHealthReport.ps1`](scripts/Get-InfraHealthReport.ps1) | Audits AD DS password policy, DNS forwarders, DHCP authorization/scopes, Storage Spaces health, iSCSI sessions, and Hyper-V replication state. |

---

## Repository Structure

```text
.
├── README.md
├── LICENSE
├── .gitignore
├── 01-Virtualization-and-OS-Build/
├── 02-Server-Core-and-IP-Addressing/
├── 03-Active-Directory-Domain-Services/
├── 04-Group-Policy-and-Security-Baseline/
├── 05-Multi-Site-DHCP-Services/
├── 06-DNS-and-External-Forwarding/
├── 07-Storage-Spaces/
├── 08-iSCSI-Target-and-Initiator/
├── 09-Hyper-V-and-VM-Replication/
├── 10-WSUS-Update-Governance/
├── 11-WDS-Deployment-Scope/
└── scripts/
```

Each numbered module contains its own `README.md` and `screenshots/` evidence folder.

---

## Skills Demonstrated

- Windows Server 2019 Server Core and Desktop Experience administration
- Active Directory Domain Services, DNS, and Group Policy
- Multi-site DHCP design, superscopes, multicast scopes, options, and reservations
- Storage Spaces and iSCSI target/initiator configuration
- Hyper-V virtualization and Kerberos-authenticated VM replication
- WSUS update governance and PowerShell automation
- Infrastructure validation and troubleshooting

## Conclusion

This project demonstrates end-to-end Windows Server infrastructure administration across identity, networking, storage, virtualization, and update management. The three-server design separates domain identity from infrastructure workloads and documents each configuration with screenshot evidence.

**Author:** Akinlawon Dada
