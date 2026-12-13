<#
.SYNOPSIS
Deploys a Windows Server 2019 Server Core Active Directory Domain Controller and DNS server.

.DESCRIPTION
Configures deterministic static IPv4 addressing and loopback DNS BEFORE promoting the server
to avoid the Install-ADDSForest dynamic-IP warning, installs AD-Domain-Services and DNS,
creates the root forest, configures external DNS forwarders, and enforces the baseline
domain password policy.

.EXAMPLE
.\Deploy-DomainController.ps1 -DomainName "akinlawon.local" -StaticIP "192.168.106.140" -Gateway "192.168.106.2" -WhatIf
#>

[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [string]$DomainName = 'akinlawon.local',
    [string]$InterfaceAlias = 'Ethernet0',
    [string]$StaticIP = '192.168.106.140',
    [ValidateRange(1, 32)][int]$PrefixLength = 24,
    [string]$Gateway = '192.168.106.2',
    [string[]]$Forwarders = @('8.8.8.8'),
    [int]$MaxPasswordAgeDays = 30
)

$ErrorActionPreference = 'Stop'

# 1. Pre-stage static IPv4 and loopback DNS prior to AD DS promotion
$existingIp = Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -eq $StaticIP }

if (-not $existingIp -and $PSCmdlet.ShouldProcess($InterfaceAlias, "Assign static IP $StaticIP/$PrefixLength and gateway $Gateway")) {
    Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Remove-NetIPAddress -Confirm:$false -ErrorAction SilentlyContinue
    New-NetIPAddress -InterfaceAlias $InterfaceAlias -IPAddress $StaticIP -PrefixLength $PrefixLength -DefaultGateway $Gateway | Out-Null
    Set-DnsClientServerAddress -InterfaceAlias $InterfaceAlias -ServerAddresses @('127.0.0.1')
}

# 2. Install AD DS and DNS features
if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Install AD-Domain-Services and DNS features')) {
    Install-WindowsFeature -Name AD-Domain-Services, DNS -IncludeManagementTools
}

# 3. Promote forest root (prompts securely for DSRM password)
if ($PSCmdlet.ShouldProcess($DomainName, 'Promote new Active Directory forest')) {
    $dsrmPassword = Read-Host 'Enter Directory Services Restore Mode (DSRM) password' -AsSecureString
    Install-ADDSForest `
        -DomainName $DomainName `
        -SafeModeAdministratorPassword $dsrmPassword `
        -InstallDns:$true `
        -Force:$true
}

# 4. Post-reboot configuration: DNS forwarders & domain password age
if ($PSCmdlet.ShouldProcess($DomainName, "Add DNS forwarders ($($Forwarders -join ', ')) and set MaxPasswordAge=$MaxPasswordAgeDays days")) {
    foreach ($fwd in $Forwarders) {
        Add-DnsServerForwarder -IPAddress $fwd -ErrorAction SilentlyContinue
    }
    Set-ADDefaultDomainPasswordPolicy -Identity $DomainName -MaxPasswordAge (New-TimeSpan -Days $MaxPasswordAgeDays)

    Get-DnsServerForwarder | Select-Object IPAddress, UseRootHint, EnableReordering
    Get-ADDefaultDomainPasswordPolicy | Select-Object MaxPasswordAge, MinPasswordLength, ComplexityEnabled, PasswordHistoryCount
}
