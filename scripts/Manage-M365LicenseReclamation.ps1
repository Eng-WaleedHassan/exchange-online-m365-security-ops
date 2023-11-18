<#
.SYNOPSIS
    Identifies assigned Microsoft 365 licenses held by inactive or disabled accounts for cost optimization.
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param(
    [int]$InactiveDays = 45,
    [string]$ExportCsv = "./reports/inactive-licenses.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Get-MgContext)) {
    throw "Connect to Microsoft Graph first: Connect-MgGraph -Scopes 'User.Read.All','AuditLog.Read.All'"
}

$cutoffDate = (Get-Date).AddDays(-$InactiveDays)
$users = Get-MgUser -All -Property Id, DisplayName, UserPrincipalName, AccountEnabled, AssignedLicenses, SignInActivity

$candidates = foreach ($u in $users) {
    if ($u.AssignedLicenses.Count -eq 0) { continue }

    $lastSignIn = $u.SignInActivity.LastSignInDateTime
    $isDisabled = ($u.AccountEnabled -eq $false)
    $isStale = ($null -eq $lastSignIn -or $lastSignIn -lt $cutoffDate)

    if ($isDisabled -or $isStale) {
        [PSCustomObject]@{
            DisplayName       = $u.DisplayName
            UserPrincipalName = $u.UserPrincipalName
            AccountEnabled    = $u.AccountEnabled
            LicenseCount      = $u.AssignedLicenses.Count
            LastSignInUtc     = if ($lastSignIn) { $lastSignIn.ToString('u') } else { 'NEVER' }
            ReclaimReason     = if ($isDisabled) { 'AccountDisabled' } else { "InactiveOver${InactiveDays}Days" }
        }
    }
}

$outDir = Split-Path -Path $ExportCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$candidates | Export-Csv -Path $ExportCsv -NoTypeInformation -Encoding UTF8
Write-Output "Identified $(@($candidates).Count) license reclamation candidates -> $ExportCsv"
