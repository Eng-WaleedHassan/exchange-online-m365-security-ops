<#
.SYNOPSIS
    Audits Exchange Online accepted domains for SPF, DKIM, and DMARC DNS compliance plus risky transport rules.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string[]]$Domains,

    [string]$OutputJson = "./reports/exo-mailflow-audit.json"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$dnsFindings = foreach ($domain in $Domains) {
    $txtRecords = (Resolve-DnsName -Name $domain -Type TXT -ErrorAction SilentlyContinue).Strings
    $spf = $txtRecords | Where-Object { $_ -match '^v=spf1' } | Select-Object -First 1

    $dmarcTxt = (Resolve-DnsName -Name "_dmarc.$domain" -Type TXT -ErrorAction SilentlyContinue).Strings
    $dmarc = $dmarcTxt | Where-Object { $_ -match '^v=DMARC1' } | Select-Object -First 1

    $dkim1 = Resolve-DnsName -Name "selector1._domainkey.$domain" -Type CNAME -ErrorAction SilentlyContinue
    $dkim2 = Resolve-DnsName -Name "selector2._domainkey.$domain" -Type CNAME -ErrorAction SilentlyContinue

    [PSCustomObject]@{
        Domain         = $domain
        SPFRecord      = if ($spf) { $spf } else { 'MISSING' }
        DMARCRecord    = if ($dmarc) { $dmarc } else { 'MISSING' }
        DKIMSelector1  = if ($dkim1) { $dkim1.NameHost } else { 'MISSING' }
        DKIMSelector2  = if ($dkim2) { $dkim2.NameHost } else { 'MISSING' }
        ComplianceFlag = if ($spf -and $dmarc -and $dkim1) { 'PASS' } else { 'ACTION_REQUIRED' }
    }
}

$transportRules = @()
if (Get-Command Get-TransportRule -ErrorAction SilentlyContinue) {
    $transportRules = Get-TransportRule | Where-Object { $_.SetSCL -eq -1 -or $_.RedirectMessageTo } |
        Select-Object Name, State, SetSCL, RedirectMessageTo
}

$report = [PSCustomObject]@{
    GeneratedUtc          = (Get-Date).ToUniversalTime().ToString('o')
    DomainSecurityChecks  = $dnsFindings
    HighRiskTransportRules = $transportRules
}

$outDir = Split-Path -Path $OutputJson -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$report | ConvertTo-Json -Depth 5 | Set-Content -Path $OutputJson -Encoding UTF8
Write-Output "Mail flow and DNS audit saved to $OutputJson"
