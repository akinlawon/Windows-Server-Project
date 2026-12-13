<#
.SYNOPSIS
Idempotently provisions multi-site DHCP scopes, superscope, multicast scope, and reservations.

.DESCRIPTION
Configures the four Contoso Pharmaceuticals Toronto and Montreal IPv4 scopes, groups the
Montreal scopes into Akinlawon-Superscope, creates Akinlawon Multicast Scope, configures
router/DNS options, adds reservation PC1, and checks AD DS DHCP authorization state
(diagnosing Error 20079 if stale directory entries exist).

.EXAMPLE
.\New-MultiSiteDhcpScopes.ps1 -DnsServerIP "192.168.106.140" -WhatIf
#>

[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$DomainName = 'akinlawon.local',
    [string]$DnsServerIP = '192.168.106.140',
    [string]$DhcpServerFqdn = 'akinlawon-srv1.akinlawon.local',
    [string]$DhcpServerIP = '192.168.106.141',
    [string]$ReservationMac = '00-0C-29-4E-07-C7'
)

$ErrorActionPreference = 'Stop'

$scopes = @(
    @{ Name = 'Akinlawon-TorontoLab';     Subnet = '192.168.10.0'; Start = '192.168.10.10'; End = '192.168.10.200'; Router = '192.168.10.1' },
    @{ Name = 'Akinlawon-TorontoOffice';  Subnet = '192.168.20.0'; Start = '192.168.20.10'; End = '192.168.20.200'; Router = '192.168.20.1' },
    @{ Name = 'Akinlawon-MontrealLab';    Subnet = '192.168.30.0'; Start = '192.168.30.10'; End = '192.168.30.200'; Router = '192.168.30.1' },
    @{ Name = 'Akinlawon-MontrealOffice'; Subnet = '192.168.40.0'; Start = '192.168.40.10'; End = '192.168.40.200'; Router = '192.168.40.1' }
)

# Check AD DS DHCP authorization (avoids blind Error 20079 failures)
$authorized = Get-DhcpServerInDC -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -eq $DhcpServerIP }
if (-not $authorized -and $PSCmdlet.ShouldProcess($DhcpServerFqdn, 'Authorize DHCP server in Active Directory')) {
    Add-DhcpServerInDC -DnsName $DhcpServerFqdn -IPAddress $DhcpServerIP
}

foreach ($s in $scopes) {
    $existing = Get-DhcpServerv4Scope -ScopeId $s.Subnet -ErrorAction SilentlyContinue
    if (-not $existing -and $PSCmdlet.ShouldProcess($s.Name, "Create IPv4 scope $($s.Start)-$($s.End)")) {
        Add-DhcpServerv4Scope `
            -Name $s.Name `
            -StartRange $s.Start `
            -EndRange $s.End `
            -SubnetMask '255.255.255.0' `
            -LeaseDuration (New-TimeSpan -Days 8) `
            -State Active

        Set-DhcpServerv4OptionValue -ScopeId $s.Subnet -Router $s.Router -DnsServer $DnsServerIP -DnsDomain $DomainName
    }
}

# Group Montreal scopes into Akinlawon-Superscope
$montrealScopes = @('192.168.30.0', '192.168.40.0')
if ($PSCmdlet.ShouldProcess('Akinlawon-Superscope', 'Add Montreal scopes to superscope')) {
    Add-DhcpServerv4Superscope -SuperscopeName 'Akinlawon-Superscope' -ScopeId $montrealScopes -ErrorAction SilentlyContinue
}

# Provision Multicast Scope
$mcast = Get-DhcpServerv4MulticastScope -Name 'Akinlawon Multicast Scope' -ErrorAction SilentlyContinue
if (-not $mcast -and $PSCmdlet.ShouldProcess('Akinlawon Multicast Scope', 'Create multicast scope 239.1.1.0-239.1.1.255')) {
    Add-DhcpServerv4MulticastScope `
        -Name 'Akinlawon Multicast Scope' `
        -StartRange '239.1.1.0' `
        -EndRange '239.1.1.255' `
        -Ttl 32 `
        -State Active
}

# Add PC1 reservation in TorontoOffice
$res = Get-DhcpServerv4Reservation -ScopeId '192.168.20.0' -ErrorAction SilentlyContinue | Where-Object { $_.IPAddress -eq '192.168.20.22' }
if (-not $res -and $PSCmdlet.ShouldProcess('PC1 (192.168.20.22)', 'Create DHCP reservation in TorontoOffice')) {
    Add-DhcpServerv4Reservation -ScopeId '192.168.20.0' -IPAddress '192.168.20.22' -ClientId $ReservationMac -Name 'PC1'
}

Get-DhcpServerv4Scope | Select-Object ScopeId, Name, State, StartRange, EndRange
