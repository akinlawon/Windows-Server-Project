# VMware Provisioning & OS Installation

[Architecture Overview](../README.md) | Next: [Server Core & IP Addressing](../02-Server-Core-and-IP-Addressing/README.md)

## Overview

Contoso Pharmaceuticals requires an isolated three-server infrastructure separating Tier-0 domain identity from downstream DHCP, storage, virtualization, and update-management workloads.

| VMware VM Name | Guest Hostname | Windows Server 2019 Edition | Hardware Allocation |
|---|---|---|---|
| `AKINLAWON-DC-CO` | `AKINLAWON-DC-CO` | Datacenter Evaluation (Server Core) | 2 vCPU, 2,048 MB RAM, 60 GB NVMe split disk, NAT |
| `Akinlawon-srv1` | `Akinlawon-srv1` | Datacenter Evaluation (Desktop Experience) | 2 vCPU, 2,048 MB RAM, 60 GB split disk, NAT |
| `akinlawon-srv2` | `akinlawon-srv2` | Datacenter Evaluation (Desktop Experience) | 2 vCPU, 2,048 MB RAM, 60 GB split disk, NAT |

---

## 1. Domain Controller VM Provisioning (`AKINLAWON-DC-CO`)

- **Problem:** A domain controller requires isolated virtual hardware, explicit storage/network sizing, and a minimal OS footprint free of GUI overhead and unnecessary attack surface.
- **Solution:** Used VMware Workstation's **Custom (advanced)** wizard (Workstation 25H2 compatibility) to allocate 2 vCPUs, 2,048 MB RAM, NAT networking, and a 60 GB NVMe split disk, then installed **Windows Server 2019 Datacenter Evaluation (Server Core)**.
- **Steps Taken:**

1. Selected **Custom (advanced)** in the New Virtual Machine Wizard to control CPU, RAM, disk controller, and network adapter choices explicitly rather than accepting typical defaults.

![VMware custom virtual machine wizard](screenshots/vm-custom-wizard.png)
*Screenshot check:* Confirms Custom (advanced) provisioning mode selected in VMware Workstation.

2. Set hardware compatibility to **Workstation 25H2** and selected **Microsoft Windows → Windows Server 2019** so VMware configures compatible virtual hardware and ACPI defaults.

![VMware hardware compatibility selection](screenshots/vm-compatibility.png)
*Screenshot check:* Confirms Workstation 25H2 virtual hardware compatibility level.

![Windows Server 2019 guest operating system selection](screenshots/vm-guest-os.png)
*Screenshot check:* Confirms Windows Server 2019 selected as the guest operating system profile.

3. Named the VM `AKINLAWON-DC-CO` and allocated **2 processors**, **2,048 MB RAM**, and **NAT** networking so the guest shares the `192.168.106.0/24` virtual subnet with outbound NAT gateway `192.168.106.2`.

![Domain-controller VM name and datastore path](screenshots/vm-dc-name.png)
*Screenshot check:* Shows hypervisor object name `AKINLAWON-DC-CO` and its local VM storage directory.

![VMware processor configuration](screenshots/vm-processor.png)
*Screenshot check:* Confirms 2 virtual processor cores assigned to support AD DS and DNS workloads.

![Domain-controller VM memory allocation](screenshots/vm-dc-memory.png)
*Screenshot check:* Confirms 2,048 MB RAM allocation for the Server Core domain controller.

![VMware NAT network selection](screenshots/vm-nat.png)
*Screenshot check:* Confirms NAT networking selected so all three VMs share an isolated subnet with external egress.

4. Configured a new **NVMe** virtual disk of **60 GB** split into multiple files (`AKINLAWON-DC-CO.vmdk`) for host portability.

![Selecting NVMe controller for the virtual disk](screenshots/vm-disk-type.png)
*Screenshot check:* Confirms NVMe virtual disk controller selection.

![Creating a new VMware virtual disk](screenshots/vm-new-disk.png)
*Screenshot check:* Confirms creation of a dedicated new virtual disk rather than reusing an existing VMDK.

![60 GB virtual disk capacity and split option](screenshots/vm-disk.png)
*Screenshot check:* Shows 60 GB capacity configured with the split-into-multiple-files option.

![Domain-controller virtual disk path confirmation](screenshots/vm-dc-disk-file.png)
*Screenshot check:* Confirms the virtual disk file `AKINLAWON-DC-CO.vmdk`.

5. Booted Windows Setup, selected **Windows Server 2019 Datacenter Evaluation** *(Server Core, without Desktop Experience)* onto the 60 GB unallocated drive, completed installation, and set the local `Administrator` password at first sign-in.

![Windows Server Core edition selection](screenshots/server-core-edition.png)
*Screenshot check:* Confirms selection of the non-GUI Server Core edition (`Windows Server 2019 Datacenter Evaluation`) for minimal Tier-0 footprint.

![Selecting the 60 GB installation disk on the DC](screenshots/vm-dc-install-disk.png)
*Screenshot check:* Shows the unallocated 60 GB virtual drive targeted for OS installation.

![Server Core Windows Setup installation progress](screenshots/vm-dc-install-progress.png)
*Screenshot check:* Captures Windows Setup copying and installing Server Core system files.

![Server Core initial Administrator password prompt](screenshots/vm-dc-first-signin.png)
*Screenshot check:* Shows the mandatory post-install prompt requiring an initial `Administrator` password before entering `sconfig`.

---

## 2. Primary Infrastructure Server (`Akinlawon-srv1` / `Akinlawon-srv1`)

- **Problem:** Downstream roles (DHCP, Storage Spaces, iSCSI Target, Hyper-V, WSUS) need a separate member server with full Desktop Experience GUI consoles so Tier-0 AD DS remains isolated on the Server Core DC.
- **Solution:** Provisioned `Akinlawon-srv1` using deferred OS installation (`I will install the operating system later`), verified the hardware summary, and installed **Windows Server 2019 Datacenter Evaluation (Desktop Experience)**.
- **Steps Taken:**

1. Selected deferred OS installation, named the VM `Akinlawon-srv1`, and verified the hardware summary (2 vCPU, 2,048 MB RAM, NAT, 60 GB split disk) before power-on.

![Selecting deferred OS installation for Server 1](screenshots/vm-install-later.png)
*Screenshot check:* Confirms deferred OS installation so virtual hardware can be audited before booting the ISO.

![Server 1 VM name and host path](screenshots/vm-server1-name.png)
*Screenshot check:* Confirms VMware inventory name `Akinlawon-srv1`.

![Server 1 VMware hardware configuration summary](screenshots/vm-configuration.png)
*Screenshot check:* Summarizes 2 vCPUs, 2,048 MB memory, NAT adapter, and 60 GB split disk prior to VM creation.

2. Booted Windows Setup, chose **Windows Server 2019 Datacenter Evaluation (Desktop Experience)**, targeted the 60 GB drive, and completed OS installation.

![Windows Setup initialization on Server 1](screenshots/vm-server1-windows-setup.png)
*Screenshot check:* Confirms Windows Server 2019 Setup launched cleanly from ISO.

![Windows Server 2019 Desktop Experience edition selection](screenshots/vm-desktop-edition.png)
*Screenshot check:* Confirms selection of Desktop Experience to provide local MMC and Server Manager consoles.

![Server 1 installation disk selection](screenshots/vm-server1-install-disk.png)
*Screenshot check:* Confirms targeting of the 60 GB virtual disk on Server 1.

![Server 1 Desktop Experience installation progress](screenshots/vm-server1-install-progress.png)
*Screenshot check:* Captures Desktop Experience file installation progress on `Akinlawon-srv1`.

---

## 3. Secondary & Replica Server (`akinlawon-srv2` / `akinlawon-srv2`)

- **Problem:** iSCSI initiator testing and Hyper-V Replica disaster recovery require a second independent member server so storage and replica VMs are not colocated on `Akinlawon-srv1`.
- **Solution:** Created `akinlawon-srv2` with matching virtual hardware and installed **Windows Server 2019 Datacenter Evaluation (Desktop Experience)**.
- **Steps Taken:**

1. Provisioned `akinlawon-srv2` and confirmed its 2 vCPU / 2,048 MB / NAT / 60 GB configuration summary.

![Server 2 VM name and host path](screenshots/vm-server2-name.png)
*Screenshot check:* Confirms VMware inventory name `akinlawon-srv2`.

![Server 2 VMware hardware configuration summary](screenshots/vm-server2-summary.png)
*Screenshot check:* Confirms matching compute, memory, NAT, and 60 GB storage specifications prior to OS install.

2. Selected **Windows Server 2019 Datacenter Evaluation (Desktop Experience)** and completed Windows Setup.

![Server 2 Desktop Experience edition selection](screenshots/vm-server2-edition.png)
*Screenshot check:* Confirms Desktop Experience selected for `akinlawon-srv2` (to run Disk Management, iSCSI Initiator, and Hyper-V Manager).

![Server 2 Desktop Experience installation progress](screenshots/vm-server2-install-progress.png)
*Screenshot check:* Captures OS deployment progress on `akinlawon-srv2` prior to network configuration and domain join.

Next step: [Server Core & IP Addressing](../02-Server-Core-and-IP-Addressing/README.md)

[Back to project overview](../README.md)
