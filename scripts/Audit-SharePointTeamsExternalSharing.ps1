<#
.SYNOPSIS
    Audits SharePoint Online site collections for permissive Anonymous/Anyone external sharing links.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$AdminUrl,
    [string]$OutputCsv = "./reports/spo-sharing-audit.csv"
)

Connect-SPOService -Url $AdminUrl
$sites = Get-SPOSite -Limit All | Where-Object { $_.SharingCapability -ne 'Disabled' } | ForEach-Object {
    [PSCustomObject]@{
        Title             = $_.Title
        Url               = $_.Url
        SharingCapability = $_.SharingCapability.ToString()
        StorageUsageMB    = $_.StorageUsageCurrent
        RiskFlag          = if ($_.SharingCapability -eq 'ExternalUserAndGuestSharing') { 'ANYONE_LINKS_ENABLED' } else { 'AUTHENTICATED_GUESTS' }
    }
}
$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$sites | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Audited SharePoint external sharing -> $OutputCsv"
