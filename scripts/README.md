# Windows Server PowerShell Automation

Reproducible deployment, configuration, and health-verification scripts corresponding to the `akinlawon.local` Windows Server 2019 infrastructure.

| Script | Target Host | Purpose |
|---|---|---|
| `Deploy-DomainController.ps1` | `AKINLAWON-DC-CO` | Sets static IPv4/DNS *prior* to promotion, installs AD DS + DNS, promotes the forest root, configures DNS forwarders, and sets domain password age. |
| `New-MultiSiteDhcpScopes.ps1` | `Akinlawon-srv1` | Installs/checks DHCP authorization, provisions the four Toronto & Montreal `/24` scopes, `Akinlawon-Superscope`, multicast scope, options, and `PC1` reservation. |
| `Enable-HyperVReplica.ps1` | `akinlawon-srv2` & `Akinlawon-srv1` | Enables the Hyper-V Replica firewall listener, configures replica server settings, enables VM replication, and verifies replication state. |
| `Get-InfraHealthReport.ps1` | Domain / Member Servers | Audits AD DS password policy, DNS forwarders, DHCP scopes/authorization, Storage Spaces, iSCSI sessions, and Hyper-V replication health. |

## Safety & Execution Guidelines

- Run an elevated PowerShell session (`Run as Administrator`) on the target server.
- Preview changes with `-WhatIf` before applying in any environment.
- No passwords or secrets are hardcoded; DSRM credentials are prompted securely via `Read-Host -AsSecureString`.
