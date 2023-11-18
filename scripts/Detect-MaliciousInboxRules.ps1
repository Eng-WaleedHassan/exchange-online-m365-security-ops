<#
.SYNOPSIS
    Scans Exchange Online mailboxes for external forwarding and suspicious Inbox rules (RSS/Delete/Forward).
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding()]
param([string]$OutputCsv = "./reports/suspicious-inbox-rules.csv")

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$mailboxes = Get-EXOMailbox -ResultSize Unlimited -Properties ForwardingSmtpAddress, DeliverToMailboxAndForward
$findings = [System.Collections.Generic.List[object]]::new()

foreach ($mbx in $mailboxes) {
    if ($mbx.ForwardingSmtpAddress) {
        $findings.Add([PSCustomObject]@{
            Mailbox   = $mbx.UserPrincipalName
            Type      = 'MailboxForwarding'
            RuleName  = 'ForwardingSmtpAddress'
            Target    = $mbx.ForwardingSmtpAddress
            RiskLevel = 'HIGH'
        })
    }

    $rules = Get-InboxRule -Mailbox $mbx.UserPrincipalName -ErrorAction SilentlyContinue
    foreach ($r in $rules) {
        $suspicious = ($r.ForwardTo -or $r.RedirectTo -or $r.ForwardAsAttachmentTo -or ($r.DeleteMessage -and $r.MarkAsRead))
        if ($suspicious) {
            $findings.Add([PSCustomObject]@{
                Mailbox   = $mbx.UserPrincipalName
                Type      = 'InboxRule'
                RuleName  = $r.Name
                Target    = ($r.ForwardTo, $r.RedirectTo -join '; ')
                RiskLevel = 'HIGH'
            })
        }
    }
}

$outDir = Split-Path -Path $OutputCsv -Parent
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
$findings | Export-Csv -Path $OutputCsv -NoTypeInformation -Encoding UTF8
Write-Output "Scanned $(@($mailboxes).Count) mailboxes. Flagged $($findings.Count) suspicious items -> $OutputCsv"
