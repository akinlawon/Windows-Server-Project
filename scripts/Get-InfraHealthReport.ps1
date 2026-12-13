<#
.SYNOPSIS
Audits Windows Server 2019 infrastructure state across AD DS, DNS, DHCP, Storage, and Hyper-V.

.DESCRIPTION
Runs read-only verification checks for the roles installed on the current host (or queried
against the domain) and prints a structured status summary without modifying configuration.

.EXAMPLE
.\Get-InfraHealthReport.ps1 -DomainName "akinlawon.local"
#>

[CmdletBinding()]
param(
    [string]$DomainName = 'akinlawon.local'
)

Write-Host "=== Host Summary: $env:COMPUTERNAME ===" -ForegroundColor Cyan
Get-NetIPAddress -AddressFamily IPv4 |
    Where-Object { $_.InterfaceAlias -notlike '*Loopback*' } |
    Select-Object InterfaceAlias, IPAddress, PrefixLength | Format-Table -AutoSize

if (Get-Module -ListAvailable ActiveDirectory) {
    Write-Host '=== Active Directory Domain & Password Policy ===' -ForegroundColor Cyan
    Get-ADDefaultDomainPasswordPolicy -Identity $DomainName |
        Select-Object MaxPasswordAge, MinPasswordLength, ComplexityEnabled, PasswordHistoryCount, LockoutThreshold | Format-List
}

if (Get-Module -ListAvailable DnsServer) {
    Write-Host '=== DNS Server Forwarders ===' -ForegroundColor Cyan
    Get-DnsServerForwarder | Select-Object IPAddress, UseRootHint, EnableReordering | Format-List
}

if (Get-Module -ListAvailable DhcpServer) {
    Write-Host '=== DHCP Authorization & Scopes ===' -ForegroundColor Cyan
    Get-DhcpServerInDC | Format-Table -AutoSize
    Get-DhcpServerv4Scope | Select-Object ScopeId, Name, State, StartRange, EndRange | Format-Table -AutoSize
}

Write-Host '=== Storage Pools & Virtual Disks ===' -ForegroundColor Cyan
Get-StoragePool -IsPrimordial $false -ErrorAction SilentlyContinue |
    Select-Object FriendlyName, OperationalStatus, HealthStatus, Size, AllocatedSize | Format-Table -AutoSize
Get-VirtualDisk -ErrorAction SilentlyContinue |
    Select-Object FriendlyName, ResiliencySettingName, ProvisioningType, OperationalStatus, Size | Format-Table -AutoSize

if (Get-Command Get-IscsiServerTarget -ErrorAction SilentlyContinue) {
    Write-Host '=== iSCSI Targets ===' -ForegroundColor Cyan
    Get-IscsiServerTarget | Select-Object TargetName, Status, InitiatorIds | Format-Table -AutoSize
}

if (Get-Command Get-IscsiSession -ErrorAction SilentlyContinue) {
    Write-Host '=== iSCSI Initiator Sessions ===' -ForegroundColor Cyan
    Get-IscsiSession | Select-Object InitiatorNodeAddress, TargetNodeAddress, IsConnected, IsPersistent | Format-Table -AutoSize
}

if (Get-Command Get-VMReplication -ErrorAction SilentlyContinue) {
    Write-Host '=== Hyper-V Replication Health ===' -ForegroundColor Cyan
    Get-VMReplication | Select-Object VMName, State, Health, Mode, PrimaryServer, ReplicaServer | Format-Table -AutoSize
}
