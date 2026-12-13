# iSCSI Target & Initiator

[Architecture Overview](../README.md) | Previous: [Storage Spaces](../07-Storage-Spaces/README.md) | Next: [Hyper-V & Replication](../09-Hyper-V-and-VM-Replication/README.md)

## Overview

IP-based SAN storage was deployed between `Akinlawon-srv1` (`192.168.106.141`, Target) and `akinlawon-srv2` (`192.168.106.142`, Initiator) so `akinlawon-srv2` can mount dedicated block storage backed by `Akinlawon-srv1`'s `E:\` Storage Spaces volume.

---

## 1. Provision iSCSI Target & Virtual Disk (`Akinlawon-srv1`)

- **Problem:** `akinlawon-srv2` needs a `10.0 GB` network block volume from `Akinlawon-srv1` while blocking unauthorized initiators on the subnet from accessing the LUN.
- **Solution:** Installed **iSCSI Target Server** on `Akinlawon-srv1`, created `E:\iSCSIVirtualDisks\Akinlawon.vhdx` (`10.0 GB`), and scoped target **`akinlawontarget`** exclusively to `akinlawon-srv2`'s IQN (`iqn.1991-05.com.microsoft:akinlawon-srv2.akinlawon.local`).
- **Steps Taken:**

1. Installed the **iSCSI Target Server** role service under File and Storage Services.

![Selecting iSCSI Target Server role service](screenshots/iscsi-role-selection.png)
*Screenshot check:* Shows `iSCSI Target Server` selected in Server Manager on `Akinlawon-srv1`.

2. Created iSCSI virtual disk `Akinlawon` (`10.0 GB`) on `E:\` (`AkinlawonVD`) and bound it to new target `akinlawontarget`.

![Selecting Storage Spaces volume E: for iSCSI VHDX](screenshots/iscsi-disk-location.png)
*Screenshot check:* Confirms placement of the iSCSI VHDX on `E:\` (backed by Storage Spaces `AkinlawonVD`).

![Setting iSCSI virtual disk size to 10 GB](screenshots/iscsi-disk-size.png)
*Screenshot check:* Confirms `10.0 GB` virtual disk capacity for `Akinlawon.vhdx`.

![Naming the iSCSI target akinlawontarget](screenshots/iscsi-target-name.png)
*Screenshot check:* Confirms target name `akinlawontarget` configured in the New iSCSI Virtual Disk Wizard.

3. Added `akinlawon-srv2`'s IQN under Access Servers, reviewed CHAP settings (`Disabled` in lab), confirmed the configuration summary, and verified creation in Server Manager.

![Authorizing akinlawon-srv2 initiator IQN](screenshots/iscsi-initiator-access.png)
*Screenshot check:* Shows `akinlawon-srv2`'s exact IQN added as the sole authorized initiator.

![Reviewing iSCSI CHAP authentication options](screenshots/iscsi-authentication.png)
*Screenshot check:* Confirms CHAP and Reverse CHAP are disabled.

![Confirming iSCSI virtual disk and target configuration](screenshots/iscsi-target-settings.png)
*Screenshot check:* Verifies `E:\iSCSIVirtualDisks\Akinlawon.vhdx` (`10.0 GB`), target `akinlawontarget`, IQN `iqn.1991-05.com.microsoft:akinlawon-srv2.akinlawon.local`, and CHAP `Disabled`.

![iSCSI virtual disk creation completion](screenshots/iscsi-target-creation.png)
*Screenshot check:* Confirms both virtual disk and target creation succeeded.

![Server Manager iSCSI Virtual Disks and Targets overview](screenshots/iscsi-target-created-view.png)
*Screenshot check:* Shows `E:\iSCSIVirtualDisks\Akinlawon.vhdx` and target `iqn.1991-05.com.microsoft:akinlawon-srv1-akinlawontarget-target` ready (`Not Connected` prior to initiator logon).

---

## 2. Connect Initiator & Format Block Volume (`akinlawon-srv2`)

- **Problem:** Even after connecting an iSCSI target, Windows leaves the newly presented LUN `Offline` and `Uninitialized` until partitioned and formatted.
- **Solution:** Connected `akinlawon-srv2` to `192.168.106.141` via iSCSI Initiator, brought `Disk 1` (`9.98 GB`) online in Disk Management, initialized it, and formatted it as NTFS on drive letter **`E:\`**.
- **Steps Taken:**

1. Connected to `iqn.1991-05.com.microsoft:akinlawon-srv1-akinlawontarget-target` in iSCSI Initiator (`Status: Connected`).

![iSCSI Initiator showing connected status to akinlawontarget](screenshots/iscsi-connected.png)
*Screenshot check:* Proves active iSCSI session (`Status: Connected`) between `akinlawon-srv2` and `akinlawon-srv1`'s target IQN.

2. In **Disk Management**, brought `Disk 1` online, initialized its partition table, and formatted a `9.98 GB` NTFS volume mounted as `E:\`.

![Bringing the new iSCSI Disk 1 online in Disk Management](screenshots/iscsi-online-disk.png)
*Screenshot check:* Shows `Disk 1` initially `Offline` in Disk Management with the `Online` context action selected.

![Initializing Disk 1 in Disk Management](screenshots/iscsi-initialize-disk.png)
*Screenshot check:* Confirms partition-style initialization for the `9.98 GB` iSCSI LUN.

![Formatting the iSCSI volume as NTFS](screenshots/iscsi-format-volume.png)
*Screenshot check:* Shows `NTFS` formatting selected inside the New Simple Volume Wizard.

![Disk Management confirming 9.98 GB NTFS volume E: online](screenshots/iscsi-volume.png)
*Screenshot check:* Verifies `Disk 1 | Basic | 9.98 GB | Online` mounted as `New Volume (E:) | 9.98 GB NTFS | Healthy (Primary Partition)` alongside `C:\` (`59.40 GB`) and DVD `D:\`.

Next step: [Hyper-V & Replication](../09-Hyper-V-and-VM-Replication/README.md)

[Back to project overview](../README.md)
