<#
.SYNOPSIS
    Deploys a clean Exchange Online Transport Rule tagging external inbound emails.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$RuleName = "SEC-External-Sender-Warning-Banner"
)

$bannerHtml = '<div style="background:#FFF4CE;border-left:4px solid #D97706;padding:8px 12px;font-family:Segoe UI,Arial,sans-serif;font-size:12px;color:#1F2937;margin-bottom:10px;"><strong>External Email:</strong> Verify the sender and attachments before clicking links or sharing credentials.</div>'

if ($PSCmdlet.ShouldProcess($RuleName, "Create Exchange Online external warning transport rule")) {
    New-TransportRule -Name $RuleName `
        -FromScope NotInOrganization `
        -SentToScope InOrganization `
        -ApplyHtmlDisclaimerLocation Prepend `
        -ApplyHtmlDisclaimerText $bannerHtml `
        -ApplyHtmlDisclaimerFallbackAction Wrap `
        -Priority 0
    Write-Output "Created transport rule: $RuleName"
}
