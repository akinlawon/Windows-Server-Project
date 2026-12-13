# Multi-Site DHCP Services

[Architecture Overview](../README.md) | Previous: [Group Policy](../04-Group-Policy-and-Security-Baseline/README.md) | Next: [DNS & Forwarding](../06-DNS-and-External-Forwarding/README.md)

## Overview

Contoso Pharmaceuticals operates lab and office networks across **Toronto** and **Montreal** requiring centralized IPv4 lease pools, automated gateway/DNS option delivery, superscope grouping, multicast allocation, and static MAC reservations.

| Scope Name | Subnet / Mask | Address Range | Lease | Options Configured |
|---|---|---|---|---|
| `Akinlawon-TorontoLab` | `192.168.10.0/24` | `192.168.10.10` – `192.168.10.200` | 8 days | Router `192.168.10.1`, DNS `192.168.106.140`, Domain `akinlawon.local` |
| `Akinlawon-TorontoOffice` | `192.168.20.0/24` | `192.168.20.10` – `192.168.20.200` | 8 days | Router `192.168.20.1`, DNS `192.168.106.140`, Domain `akinlawon.local` |
| `Akinlawon-MontrealLab` | `192.168.30.0/24` | `192.168.30.10` – `192.168.30.200` | 8 days | Router `192.168.30.1`, DNS `192.168.106.140`, Domain `akinlawon.local` |
| `Akinlawon-MontrealOffice` | `192.168.40.0/24` | `192.168.40.10` – `192.168.40.200` | 8 days | Router `192.168.40.1`, DNS `192.168.106.140`, Domain `akinlawon.local` |
| `Akinlawon Multicast Scope` | Multicast | `239.1.1.0` – `239.1.1.255` | Multicast (TTL `32`) | — |

---

## 1. DHCP Role Installation & Authorization Troubleshooting (`Error 20079`)

- **Problem:** Clients across Toronto and Montreal subnets require centralized IP assignment from an AD-authorized DHCP server, and during post-install configuration the wizard returned **Error Code `20079`** (*"The specified servers are already present in the directory service"*).
- **Solution:** Installed the DHCP Server role and RSAT tools on `Akinlawon-srv1`, documented the exact `20079` AD DS object collision, and added `Get-DhcpServerInDC` reconciliation logic in [`New-MultiSiteDhcpScopes.ps1`](../scripts/New-MultiSiteDhcpScopes.ps1).
- **Steps Taken:**

1. Selected **DHCP Server** and management tools in Server Manager on `Akinlawon-srv1` and completed role installation.

![Selecting DHCP Server role in Server Manager](screenshots/dhcp-role-selection.png)
*Screenshot check:* Shows the DHCP Server role selected for `Akinlawon-srv1.akinlawon.local` in the Add Roles and Features Wizard.

![DHCP Server role installation result](screenshots/dhcp-role-result.png)
*Screenshot check:* Confirms DHCP binaries installed with the post-install configuration prompt (*"Complete DHCP configuration"*).

2. Ran the DHCP Post-Install configuration wizard and recorded the exact authorization state.

![DHCP authorization Error Code 20079](screenshots/dhcp-authorization.png)
*Screenshot check:* Shows `Creating security groups ... Done` and `Authorizing DHCP server ... Failed` with **Error Code `20079`** (*"The specified servers are already present in the directory service"*), proving AD security groups succeeded while a pre-existing `CN=NetServices` entry blocked duplicate authorization.

---

## 2. Four Site Scopes & Network Options (`003`, `006`, `015`)

- **Problem:** Each Toronto and Montreal network needs non-overlapping IP pools and automated delivery of default gateways, internal AD DNS (`192.168.106.140`), and domain suffix `akinlawon.local`.
- **Solution:** Provisioned all four `/24` IPv4 scopes with 8-day leases and standardized DHCP Options `003 Router`, `006 DNS Servers`, and `015 DNS Domain Name`.
- **Steps Taken:**

1. Created `Akinlawon-TorontoLab` (`192.168.10.10–200`, 8-day lease) and `Akinlawon-TorontoOffice` (`192.168.20.10–200`).

![TorontoLab scope IPv4 range](screenshots/dhcp-toronto-range.png)
*Screenshot check:* Confirms TorontoLab start IP `192.168.10.10`, end IP `192.168.10.200`, and `/24` (`255.255.255.0`) mask.

![TorontoLab 8-day lease duration](screenshots/dhcp-lease-duration.png)
*Screenshot check:* Confirms the standard 8-day IPv4 lease duration configured for wired/desktop client scopes.

![TorontoOffice scope IPv4 range](screenshots/dhcp-office-range.png)
*Screenshot check:* Confirms TorontoOffice pool `192.168.20.10` – `192.168.20.200` (`/24`).

2. Created `Akinlawon-MontrealLab` (`192.168.30.10–200`) and `Akinlawon-MontrealOffice` (`192.168.40.10–200`).

![MontrealLab scope IPv4 range](screenshots/dhcp-montreal-lab-range.png)
*Screenshot check:* Confirms MontrealLab pool `192.168.30.10` – `192.168.30.200` (`/24`).

![MontrealOffice scope IPv4 range](screenshots/dhcp-montreal-office-range.png)
*Screenshot check:* Confirms MontrealOffice pool `192.168.40.10` – `192.168.40.200` (`/24`).

3. Configured router (`192.168.X.1`), DNS server (`192.168.106.140`), and parent domain (`akinlawon.local`), then verified all four scopes active alongside the populated Scope Options table.

![Configuring Option 003 Default Gateway on TorontoLab](screenshots/dhcp-toronto-gateway.png)
*Screenshot check:* Shows default gateway `192.168.10.1` entered for Option `003` on TorontoLab.

![Configuring Option 006 DNS and Option 015 Domain on TorontoLab](screenshots/dhcp-toronto-dns.png)
*Screenshot check:* Shows `Parent domain: akinlawon.local` and DNS Server `192.168.106.140` configured for DHCP clients.

![All four IPv4 scopes active in DHCP console](screenshots/dhcp-scopes.png)
*Screenshot check:* Confirms all four scopes (`192.168.10.0`, `192.168.20.0`, `192.168.30.0`, `192.168.40.0`) show `** Active **` status in the DHCP MMC.

![Verified scope options 003, 006, and 015 in DHCP console](screenshots/dhcp-scope-options.png)
*Screenshot check:* Verifies `003 Router: 192.168.10.1`, `006 DNS Servers: 192.168.106.140`, and `015 DNS Domain Name: akinlawon.local` active on the scope.

---

## 3. Montreal Superscope & Multicast Scope

- **Problem:** Multi-subnet Montreal hosts sharing physical switching need unified superscope management, and multicast workloads require a separate MADCAP address pool (`239.x.x.x`).
- **Solution:** Grouped both Montreal scopes under **`Akinlawon-Superscope`** and created **`Akinlawon Multicast Scope`** (`239.1.1.0–239.1.1.255`, TTL `32`).
- **Steps Taken:**

1. Selected `Akinlawon-MontrealLab` and `Akinlawon-MontrealOffice` in the New Superscope Wizard and verified both active inside `Akinlawon-Superscope`.

![Selecting Montreal scopes for Akinlawon-Superscope](screenshots/dhcp-superscope-selection.png)
*Screenshot check:* Shows selection of the `192.168.30.0` and `192.168.40.0` Montreal scopes during superscope creation.

![Akinlawon-Superscope in DHCP console](screenshots/dhcp-superscope.png)
*Screenshot check:* Confirms `Superscope Akinlawon-Superscope` active in DHCP MMC with both Montreal scopes nested underneath (`** Active **`).

2. Created `Akinlawon Multicast Scope` (`239.1.1.0–239.1.1.255`, TTL `32`), configured lease duration, and verified it active under IPv4.

![Naming Akinlawon Multicast Scope](screenshots/dhcp-multicast-name.png)
*Screenshot check:* Shows `Akinlawon Multicast Scope` defined in the New Multicast Scope Wizard.

![Multicast IP range and TTL configuration](screenshots/dhcp-multicast-range.png)
*Screenshot check:* Confirms multicast pool `239.1.1.0` – `239.1.1.255` with hop-limit `TTL = 32`.

![Multicast scope lease duration](screenshots/dhcp-multicast-lease.png)
*Screenshot check:* Shows multicast lease duration configuration before activation.

![Akinlawon Multicast Scope active in DHCP console](screenshots/dhcp-multicast.png)
*Screenshot check:* Verifies `Multicast Scope [Akinlawon Multicast Scope]` active in the DHCP console tree alongside its `Address Pool` and `Address Leases` nodes.

---

## 4. Client MAC Reservation (`PC1`)

- **Problem:** Designated endpoints such as `PC1` require deterministic IP assignment (`192.168.20.22`) across reboots without falling back to static local configuration.
- **Solution:** Bound reservation **`PC1`** (`192.168.20.22`) inside `Akinlawon-TorontoOffice` to `akinlawon-srv2`'s Ethernet0 MAC (`00-0C-29-4E-07-C7` from `ipconfig /all`).
- **Steps Taken:**

1. Entered `Reservation name: PC1`, `IP address: 192.168.20.22`, and `MAC address` in `New Reservation`, then verified `[192.168.20.22] PC1` under `TorontoOffice → Reservations`. *(Because `akinlawon-srv2` stayed statically addressed on `192.168.106.142` for storage/replication, no live client lease was issued on `192.168.20.0/24`.)*

![New DHCP reservation dialog for PC1](screenshots/dhcp-reservation-form.png)
*Screenshot check:* Shows the New Reservation form populating `PC1`, `192.168.20.22`, and the `00-0C-29-4E-07-C7` MAC address.

![PC1 reservation active under TorontoOffice](screenshots/dhcp-reservation.png)
*Screenshot check:* Confirms `[192.168.20.22] PC1` registered under `Scope [192.168.20.0] Akinlawon-TorontoOffice → Reservations`.

Next step: [DNS & External Forwarding](../06-DNS-and-External-Forwarding/README.md)

[Back to project overview](../README.md)
