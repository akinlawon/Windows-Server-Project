# Hyper-V & Asynchronous VM Replication

[Architecture Overview](../README.md) | Previous: [iSCSI Target & Initiator](../08-iSCSI-Target-and-Initiator/README.md) | Next: [WSUS Update Governance](../10-WSUS-Update-Governance/README.md)

## Overview

Workloads and site-level disaster recovery across `Akinlawon-srv1` and `akinlawon-srv2` were implemented by deploying **Hyper-V** on both member servers, creating `Akinlawon-VM` on `Akinlawon-srv1`, and configuring asynchronous **Hyper-V Replica** (300-second RPO) over Kerberos to `akinlawon-srv2`.

---

## 1. Install Hyper-V & Provision `Akinlawon-VM` (`Akinlawon-srv1`)

- **Problem:** Binding the single management NIC (`Ethernet0`) to a Hyper-V virtual switch during role installation can interrupt management connectivity if misconfigured, and `Akinlawon-VM` needs defined generation/memory/disk settings before replication can be enabled.
- **Solution:** Installed Hyper-V on `Akinlawon-srv1` while leaving `Ethernet0` reserved for host management, retained default VHD/VM stores, and provisioned **`Akinlawon-VM`** (Generation 1, `1,024 MB` RAM, `Not Connected` NIC, VHDX).
- **Steps Taken:**

1. Selected **Hyper-V** on `Akinlawon-srv1`, left `Ethernet0` unchecked on **Create Virtual Switches**, and verified default VM/VHD paths.

![Installing Hyper-V role on Akinlawon-srv1](screenshots/hyper-v-role-server1.png)
*Screenshot check:* Confirms Hyper-V role selection on `Akinlawon-srv1.akinlawon.local`.

![Reserving Ethernet0 rather than binding a virtual switch during install](screenshots/hyper-v-virtual-switches.png)
*Screenshot check:* Shows `Ethernet0` (`Intel(R) 82574L`) intentionally unchecked to preserve dedicated remote/host management access.

![Hyper-V default virtual hard disk and VM configuration paths](screenshots/hyper-v-default-stores.png)
*Screenshot check:* Confirms default paths (`C:\Users\Public\Documents\Hyper-V\Virtual Hard Disks` and `C:\ProgramData\Microsoft\Windows\Hyper-V`).

2. Created `Akinlawon-VM` in Hyper-V Manager (`Generation 1`, `1,024 MB` startup RAM, `Not Connected` network adapter, dedicated VHDX) and verified it listed in Hyper-V Manager.

![Selecting Generation 1 for Akinlawon-VM](screenshots/hyper-v-generation.png)
*Screenshot check:* Confirms `Generation 1` selected for `Akinlawon-VM`.

![Configuring 1,024 MB startup memory for Akinlawon-VM](screenshots/hyper-v-memory.png)
*Screenshot check:* Confirms `1,024 MB` startup memory allocation for `Akinlawon-VM`.

![Akinlawon-VM network adapter left disconnected pending virtual switch binding](screenshots/hyper-v-vm-networking.png)
*Screenshot check:* Shows `Connection: Not Connected` because no external virtual switch was bound to `Ethernet0`.

![Configuring virtual hard disk for Akinlawon-VM](screenshots/hyper-v-disk.png)
*Screenshot check:* Confirms new virtual hard disk creation for `Akinlawon-VM`.

![Akinlawon-VM visible in Hyper-V Manager](screenshots/hyper-v-vm.png)
*Screenshot check:* Confirms `Akinlawon-VM` registered on `AKINLAWON-SRV1` in Hyper-V Manager (State: `Off`).

---

## 2. Configure Replica Target Server (`akinlawon-srv2`)

- **Problem:** A fresh Hyper-V host blocks inbound replication traffic at both Windows Firewall and the Hyper-V replication listener (`vmms.exe`).
- **Solution:** Installed Hyper-V on `akinlawon-srv2`, enabled the `Hyper-V Replica HTTP Listener (TCP-In)` firewall rule, and configured Kerberos-authenticated replication storage at `C:\ReplicaStorage`.
- **Steps Taken:**

1. Installed **Hyper-V** on `akinlawon-srv2`, enabled the firewall listener rule via `Enable-NetFirewallRule`, ran `Set-VMReplicationServer`, and verified both firewall and replica status in PowerShell.

![Installing Hyper-V role on akinlawon-srv2](screenshots/hyper-v-role-server2.png)
*Screenshot check:* Confirms Hyper-V role selected on `akinlawon-srv2.akinlawon.local`.

![Configuring firewall rule and Hyper-V Replica server on akinlawon-srv2](screenshots/replica-server-settings.png)
*Screenshot check:* Shows `VIRT-HVRHTTPL-In-TCP-NoScope` (`Enabled: True`, `Action: Allow`) and `Get-VMReplicationServer` returning `RepEnabled: True | AuthType: Kerb | KerbAuthPort: 80 | AllowAnyServer: True`.

---

## 3. Enable & Verify VM Replication (`Akinlawon-srv1` → `akinlawon-srv2`)

- **Problem:** Without active host-to-host replication, `Akinlawon-VM` has no replica copy on `akinlawon-srv2` for disaster recovery.
- **Solution:** Enabled replication on `Akinlawon-VM` to `akinlawon-srv2` (port `80`, Kerberos), ran initial synchronization, and verified `Normal` replication health.
- **Steps Taken:**

1. Executed `Enable-VMReplication` and `Start-VMInitialReplication` on `Akinlawon-srv1`, then queried `Get-VMReplication`.

![Verifying Hyper-V replication state in PowerShell](screenshots/hyper-v-replication.png)
*Screenshot check:* Proves `Akinlawon-VM` replication active: `State: Replicating | Health: Normal | Mode: Primary | FrequencySec: 300 | PrimaryServer: Akinlawon-srv1 | ReplicaServer: akinlawon-srv2 | ReplicaPort: 80 | AuthType: Kerberos`.


Next step: [WSUS Update Governance](../10-WSUS-Update-Governance/README.md)

[Back to project overview](../README.md)
