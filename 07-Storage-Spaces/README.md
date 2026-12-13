# Storage Spaces

[Architecture Overview](../README.md) | Previous: [DNS & Forwarding](../06-DNS-and-External-Forwarding/README.md) | Next: [iSCSI Target & Initiator](../08-iSCSI-Target-and-Initiator/README.md)

## Overview

`Akinlawon-srv1` requires dedicated pooled storage separate from its `C:\` OS disk to host iSCSI virtual disks (`E:\iSCSIVirtualDisks\`).

---

## 1. Attach Physical/Virtual Disks & Create `AkinlawonPool`

- **Problem:** The 60 GB OS drive cannot be added to Storage Spaces, and unpooled disks cannot aggregate capacity across multiple drives.
- **Solution:** Attached two 10 GB VMware SCSI disks to `Akinlawon-srv1` and pooled them into **`AkinlawonPool`** (`19.0 GB` capacity).
- **Steps Taken:**

1. Added two 10 GB SCSI virtual disks via VMware's Add Hardware Wizard (`Akinlawon-srv1-1.vmdk` and companion disk).

![Adding a 10 GB SCSI virtual disk in VMware](screenshots/storage-add-disk.png)
*Screenshot check:* Shows the VMware Add Hardware Wizard provisioning an additional virtual hard disk on `Akinlawon-srv1`.

2. Opened **Storage Pools** in Server Manager, named the pool `AkinlawonPool`, and selected both unallocated `10.0 GB` disks.

![Naming the AkinlawonPool storage pool](screenshots/storage-pool-name.png)
*Screenshot check:* Confirms pool name `AkinlawonPool` configured on `Akinlawon-srv1`.

![Selecting both 10 GB physical disks for AkinlawonPool](screenshots/storage-pool-disks.png)
*Screenshot check:* Confirms selection of both `10.0 GB` disks with `Automatic` allocation into `AkinlawonPool`.

---

## 2. Create Virtual Disk `AkinlawonVD` & Format Volume `E:\`

- **Problem:** Capacity inside `AkinlawonPool` is unusable by Windows or iSCSI Target Server until sliced into a virtual disk, partitioned, and formatted with NTFS.
- **Solution:** Provisioned **`AkinlawonVD`** (`Simple` layout, `Fixed` provisioning, `16.0 GB`, `1.00 GB` write-back cache) and formatted an NTFS volume mounted as **`E:\`**.
- **Steps Taken:**

1. Configured `AkinlawonVD` with **Simple** layout (non-redundant maximum capacity) and **Fixed** provisioning (`16.0 GB` preallocated upfront).

![Selecting Simple storage layout](screenshots/storage-simple-layout.png)
*Screenshot check:* Shows `Simple` storage layout selected.

![Selecting Fixed provisioning for AkinlawonVD](screenshots/storage-fixed-provisioning.png)
*Screenshot check:* Confirms `Fixed` provisioning so the full `16.0 GB` is reserved deterministically in `AkinlawonPool`.

![Specifying virtual disk size](screenshots/storage-virtual-disk-size.png)
*Screenshot check:* Confirms `16.0 GB` capacity assigned to `AkinlawonVD`.

2. Formatted the virtual disk as **NTFS** on drive letter `E:\` via the New Volume Wizard and verified the pool dashboard in Server Manager.

![Selecting NTFS filesystem formatting](screenshots/storage-ntfs-format.png)
*Screenshot check:* Confirms `NTFS` selected for the new volume on `AkinlawonVD`.

![Reviewing volume creation summary](screenshots/storage-volume-settings.png)
*Screenshot check:* Summarizes `AkinlawonVD`, drive letter `E:`, and `NTFS` formatting prior to execution.

![Volume creation task progress](screenshots/storage-volume-creation.png)
*Screenshot check:* Captures partition initialization, NTFS formatting, and volume mount completion.

![Verified AkinlawonPool and AkinlawonVD in Server Manager](screenshots/storage-pool.png)
*Screenshot check:* Verifies `AkinlawonPool` (`Capacity: 19.0 GB`, `Free Space: 1.47 GB`), `AkinlawonVD` (`Simple | Fixed | 16.0 GB | Allocated: 16.0 GB | Volume: E: | Write-Back Cache: 1.00 GB`), and both `10.0 GB` `SAS SSD` physical disks on `SCSI0`.

Next step: [iSCSI Target & Initiator](../08-iSCSI-Target-and-Initiator/README.md)

[Back to project overview](../README.md)
