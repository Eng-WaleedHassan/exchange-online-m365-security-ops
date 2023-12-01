# Compromised M365 Account Containment Checklist
1. Block sign-in and revoke all active refresh tokens (`Revoke-MgUserSignInSession`).
2. Reset password and verify/remove unauthorized MFA methods (phone numbers/Authenticator apps added by attacker).
3. Run `Detect-MaliciousInboxRules.ps1` and purge any attacker-created forwarding/RSS-folder rules.
4. Inspect Enterprise Application OAuth consent grants for rogue third-party mail-read apps.
5. Export Unified Audit Log (`MailItemsAccessed`, `Send`, `FileDownloaded`) for the incident window.
