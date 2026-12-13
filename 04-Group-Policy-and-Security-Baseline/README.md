# Group Policy & Domain Security Baseline

[Architecture Overview](../README.md) | Previous: [Active Directory](../03-Active-Directory-Domain-Services/README.md) | Next: [Multi-Site DHCP](../05-Multi-Site-DHCP-Services/README.md)

## Overview

Consistent credential rotation and centralized update enforcement across `akinlawon.local` are implemented through the Default Domain Password Policy and a dedicated Windows Update Group Policy Object (`WSUS Policy Management`).

---

## 1. Enforce 30-Day Domain Password Policy

- **Problem:** The default AD DS password policy sets `MaxPasswordAge` to 42 days; Contoso Pharmaceuticals' security baseline requires rotating domain passwords every **30 days**.
- **Solution:** Updated the Default Domain Password Policy via PowerShell on `AKINLAWON-DC-CO` and verified all resulting password attributes.
- **Steps Taken:**

1. Exited `sconfig` to PowerShell (`15`), ran `Set-ADDefaultDomainPasswordPolicy -Identity "akinlawon.local" -MaxPasswordAge 30.00:00:00`, and inspected the policy with `Get-ADDefaultDomainPasswordPolicy`.

![PowerShell output of Get-ADDefaultDomainPasswordPolicy](screenshots/domain-password-policy.png)
*Screenshot check:* Confirms `sconfig` displays `Domain: akinlawon.local` and `Computer Name: AKINLAWON-DC-CO` (15-char NetBIOS truncation), and `Get-ADDefaultDomainPasswordPolicy` returns `MaxPasswordAge: 30.00:00:00`, `ComplexityEnabled: True`, `MinPasswordLength: 7`, `PasswordHistoryCount: 24`, and `LockoutThreshold: 0`.


---

## 2. Configure `WSUS Policy Management` GPO

- **Problem:** Allowing users to pause Windows Updates locally creates patch-compliance drift across enterprise endpoints.
- **Solution:** Created the **`WSUS Policy Management`** GPO in Group Policy Management Console (GPMC) and enabled **Remove access to "Pause updates" feature**.
- **Steps Taken:**

1. Opened Group Policy Management on `Akinlawon-srv1` and created the new GPO `WSUS Policy Management`.

![Creating the WSUS Policy Management GPO](screenshots/group-policy-object.png)
*Screenshot check:* Shows the New GPO dialog naming `WSUS Policy Management` inside Group Policy Management.

2. Edited `WSUS Policy Management` and expanded **Computer Configuration → Policies → Administrative Templates → Windows Components → Windows Update**.

![Navigating to Windows Update Administrative Templates in GPMC](screenshots/group-policy-templates.png)
*Screenshot check:* Shows navigation into `Administrative Templates` within Group Policy Management Editor.

3. Opened **Remove access to "Pause updates" feature**, set it to **Enabled**, and verified its `Enabled` state in the policy summary view.

![Locating Remove access to Pause updates setting](screenshots/group-policy-pause-setting.png)
*Screenshot check:* Shows selection of `Remove access to "Pause updates" feature` inside the Windows Update policy node.

![Enabling Remove access to Pause updates](screenshots/update-policy.png)
*Screenshot check:* Confirms `Remove access to "Pause updates" feature` is `Enabled` (supported on Windows Server 2016 / Windows 10 v1809+), removing user pause controls.

Next step: [Multi-Site DHCP Services](../05-Multi-Site-DHCP-Services/README.md)

[Back to project overview](../README.md)
