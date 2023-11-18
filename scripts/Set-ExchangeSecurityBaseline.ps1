<#
.SYNOPSIS
    Applies Exchange Online security baseline settings (modern auth, audit logging, external forwarding block).
.NOTES
    Author: Waleed Abdel Wanis Hassan (Eng-WaleedHassan)
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($PSCmdlet.ShouldProcess("Exchange Online Organization", "Enable Modern Auth and Unified Audit Log")) {
    Set-OrganizationConfig -OAuth2ClientProfileEnabled $true
    Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $true
    Write-Output "[OK] Modern Auth and Unified Audit Log enabled."
}

if ($PSCmdlet.ShouldProcess("Default Outbound Spam Policy", "Disable automatic external email forwarding")) {
    Set-HostedOutboundSpamFilterPolicy -Identity Default -AutoForwardingMode Off
    Write-Output "[OK] Automatic external email forwarding disabled on Default outbound policy."
}
