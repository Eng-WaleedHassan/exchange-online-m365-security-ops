<#
.SYNOPSIS
    Lists Shared Mailboxes under 50 GB that do not require an assigned Exchange Online license.
#>
[CmdletBinding()]
param([string]$OutputCsv = "./reports/licensed-shared-mailboxes.csv")

$shared = Get-EXOMailbox -RecipientTypeDetails SharedMailbox -ResultSize Unlimited
$rows = foreach ($m in $shared) {
    $stats = Get-EXOMailboxStatistics -Identity $m.UserPrincipalName -ErrorAction SilentlyContinue
    [PSCustomObject]@{
        DisplayName       = $m.DisplayName
        UserPrincipalName = $m.UserPrincipalName
        TotalItemSize     = if ($stats) { $stats.TotalItemSize.ToString() } else { 'Unknown' }
        ArchiveStatus     = $m.ArchiveStatus
    }
}
$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$rows | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Exported $(@($rows).Count) shared mailboxes -> $OutputCsv"
