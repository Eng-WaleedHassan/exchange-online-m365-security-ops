# Exchange On-Premises to Exchange Online Migration Notes

Key checks I always run before moving production mailboxes off on-premises Exchange 2016/2019:

- **Mailbox Size & Recoverable Items**: Check `Get-MailboxStatistics` for mailboxes exceeding 90 GB or with corrupted folder counts; enable Online Archive first if needed.
- **Public Folders & Shared Mailboxes**: Convert shared mailboxes properly after migration so they do not consume paid E3/E5 licenses.
- **Autodiscover & Internal DNS**: Keep internal SCP pointing to Exchange Hybrid until the last mailbox moves, then flip `Autodiscover` CNAME cleanly to `autodiscover.outlook.com`.
- **SMTP Relay**: Inventory every scanner, UPS, backup server, and ERP alert relay using Exchange receive connector logs before decommissioning the on-prem CAS/Mailbox server.
