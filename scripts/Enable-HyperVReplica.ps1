<#
.SYNOPSIS
Configures Hyper-V Replica target and primary VM replication.

.DESCRIPTION
Supports configuring either the Replica server role (firewall rule + Set-VMReplicationServer)
or enabling/starting replication for a primary VM, with replication status verification.

.EXAMPLE
.\Enable-HyperVReplica.ps1 -Role Replica -DefaultStorageLocation "C:\ReplicaStorage" -WhatIf

.EXAMPLE
.\Enable-HyperVReplica.ps1 -Role Primary -VMName "Akinlawon-VM" -ReplicaServerName "akinlawon-srv2" -WhatIf
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateSet('Replica', 'Primary')]
    [string]$Role,

    [string]$VMName = 'Akinlawon-VM',
    [string]$ReplicaServerName = 'akinlawon-srv2',
    [int]$ReplicaServerPort = 80,
    [ValidateSet('Kerberos', 'Certificate')]
    [string]$AuthenticationType = 'Kerberos',
    [string]$DefaultStorageLocation = 'C:\ReplicaStorage',
    [string]$AllowedPrimaryServerFqdn
)

$ErrorActionPreference = 'Stop'

if ($Role -eq 'Replica') {
    if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Enable Hyper-V Replica HTTP Listener firewall rule and configure replica server')) {
        Enable-NetFirewallRule -DisplayName 'Hyper-V Replica HTTP Listener (TCP-In)'

        if (-not (Test-Path $DefaultStorageLocation)) {
            New-Item -ItemType Directory -Path $DefaultStorageLocation -Force | Out-Null
        }

        if ($AllowedPrimaryServerFqdn) {
            Set-VMReplicationServer -ReplicationEnabled $true -AllowedAuthenticationType $AuthenticationType
            New-VMReplicationAuthorizationEntry -AllowedPrimaryServer $AllowedPrimaryServerFqdn -ReplicaStorageLocation $DefaultStorageLocation -TrustGroup 'Default'
        }
        else {
            Set-VMReplicationServer `
                -ReplicationEnabled $true `
                -AllowedAuthenticationType $AuthenticationType `
                -ReplicationAllowedFromAnyServer $true `
                -DefaultStorageLocation $DefaultStorageLocation
        }
    }
    Get-VMReplicationServer | Select-Object ReplicationEnabled, AllowedAuthenticationType, KerberosAuthenticationPort, ReplicationAllowedFromAnyServer
}
else {
    if ($PSCmdlet.ShouldProcess($VMName, "Enable and start Hyper-V replication to $ReplicaServerName")) {
        Enable-VMReplication `
            -VMName $VMName `
            -ReplicaServerName $ReplicaServerName `
            -ReplicaServerPort $ReplicaServerPort `
            -AuthenticationType $AuthenticationType

        Start-VMInitialReplication -VMName $VMName
    }
    Get-VMReplication -VMName $VMName | Select-Object VMName, State, Health, Mode, FrequencySec, PrimaryServer, ReplicaServer, AuthType
}
