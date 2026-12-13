# Active Directory Domain Services (`akinlawon.local`)

[Architecture Overview](../README.md) | Previous: [Server Core & IP Addressing](../02-Server-Core-and-IP-Addressing/README.md) | Next: [Group Policy & Security Baseline](../04-Group-Policy-and-Security-Baseline/README.md)

## Overview

Contoso Pharmaceuticals requires centralized Kerberos authentication, LDAP directory services, and domain policy enforcement across its multi-site servers. On Server Core, all AD DS deployment is driven through PowerShell.

---

## 1. Install AD DS Role & Management Tools

- **Problem:** A fresh Server Core OS lacks Active Directory binaries and the `ADDSDeployment` / `ActiveDirectory` PowerShell modules needed to build a forest.
- **Solution:** Installed `AD-Domain-Services` with `-IncludeManagementTools` via PowerShell on `AKINLAWON-DC-CO`.
- **Steps Taken:**

1. Executed `Install-WindowsFeature AD-Domain-Services -IncludeManagementTools` and verified `Success: True`, `Restart Needed: No`, and `Exit Code: Success`.

![Installing AD DS role on Server Core via PowerShell](screenshots/ad-ds-role-powershell.png)
*Screenshot check:* Confirms `AD-Domain-Services` and Group Policy management tools installed cleanly on `AKINLAWON-DC-CO` with exit code `Success`.

---

## 2. Promote Forest Root Domain Controller (`akinlawon.local`)

- **Problem:** No Active Directory forest existed to authenticate servers or manage domain-wide GPOs and DNS zones.
- **Solution:** Ran `Install-ADDSForest -DomainName "akinlawon.local"` in PowerShell to promote `AKINLAWON-DC-CO` as the root domain controller and AD-integrated DNS server.
- **Steps Taken:**

1. Invoked `Install-ADDSForest -DomainName "akinlawon.local"` and entered/confirmed the DSRM recovery password.

![Invoking Install-ADDSForest for akinlawon.local](screenshots/ad-forest-install-powershell.png)
*Screenshot check:* Shows the `Install-ADDSForest` invocation with masked DSRM recovery password prompts.

2. Reviewed prerequisite warnings (noting the static-IP warning before `sconfig` IP binding and expected DNS parent-zone delegation notice for `.local`), confirmed `DCPromo.General.3` returned `Status: Success`, and allowed the automatic post-promotion reboot.

![Domain controller promotion completion and reboot prompt](screenshots/domain-controller-promotion.png)
*Screenshot check:* Shows `Operation completed successfully` (`DCPromo.General.3`, `Status: Success`) alongside the automatic reboot dialog and the static-IP warning remediated afterward.

---

## 3. Join Member Servers (`Akinlawon-srv1` & `akinlawon-srv2`)

- **Problem:** Workgroup servers cannot leverage domain Kerberos authentication (needed for Hyper-V Replica), AD-integrated DNS registration, or domain Group Policy.
- **Solution:** Renamed each Desktop Experience server cleanly and joined both hosts to `akinlawon.local` via System Properties after setting DNS to `192.168.106.140`.
- **Steps Taken:**

1. Renamed `WIN-BBJ4NAU90IP` to `Akinlawon-srv1` and joined `akinlawon.local`.

![Akinlawon-srv1 joined to akinlawon.local](screenshots/domain-join.png)
*Screenshot check:* Shows `Computer Name/Domain Changes` confirming `"Welcome to the akinlawon.local domain"` for `Akinlawon-srv1`.

2. Renamed `WIN-092GITA1IH7` to `akinlawon-srv2` and joined `akinlawon.local`.

![akinlawon-srv2 joined to akinlawon.local](screenshots/domain-join-server2.png)
*Screenshot check:* Shows `Computer Name/Domain Changes` confirming `"Welcome to the akinlawon.local domain"` for `akinlawon-srv2`.

Next step: [Group Policy & Security Baseline](../04-Group-Policy-and-Security-Baseline/README.md)

[Back to project overview](../README.md)
