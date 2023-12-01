# Exchange Online & Microsoft 365 Security Operations Suite

Complete **Exchange Online, SharePoint Online, Teams, and Microsoft 365** administrative security toolkit covering DNS email authentication (**SPF / DKIM / DMARC**), compromised mailbox hunting (**Malicious Inbox Rules & Hidden Forwarding**), automated license reclamation, external sharing audits, and Exchange Hybrid-to-EXO migration runbooks.

## Reference Architecture

![Exchange Online & M365 Architecture](docs/images/architecture.png)

## Implementation Workflow

![M365 Security Rollout](docs/images/deployment-flow.png)

## Quick Start

```powershell
Connect-ExchangeOnline -UserPrincipalName admin@yourdomain.com

# 1. Validate SPF, DKIM, DMARC and risky Transport Rules
./scripts/Audit-ExchangeMailFlowAndDNS.ps1 -Domains @("yourdomain.com") -OutputJson "./reports/exo-dns.json"

# 2. Hunt for compromised mailbox forwarding / hidden delete rules
./scripts/Detect-MaliciousInboxRules.ps1 -OutputCsv "./reports/suspicious-rules.csv"

# 3. Identify inactive licensed accounts (45+ days) for license cost savings
./scripts/Manage-M365LicenseReclamation.ps1 -InactiveDays 45 -ExportCsv "./reports/inactive-licenses.csv"
```

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Enterprise Microsoft 365 security and governance baseline for 1,000+ users across Saudi Arabia and Egypt covering Exchange Online email authentication (SPF/DKIM/DMARC), Teams/SharePoint sprawl control, and automated license reclamation.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Licenses** | Microsoft 365 E3/E5 or Business Premium + Exchange Online / SharePoint Online |
| **Roles** | Exchange Administrator, SharePoint Administrator, Teams Administrator (via PIM) |
| **PowerShell** | ExchangeOnlineManagement, Microsoft.Graph, PnP.PowerShell, MicrosoftTeams |
| **DNS / Ports** | Public DNS zone access (TXT/CNAME for SPF/DKIM/DMARC) + TCP 443 Graph/EXO |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/exchange-online-m365-security-ops.git
   cd exchange-online-m365-security-ops
   ```
2. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Audit-ExchangeMailFlowAndDNS.ps1
   .\scripts\Audit-SharePointTeamsExternalSharing.ps1
   .\scripts\Audit-SharedMailboxLicensing.ps1
   ```

## Post-Deployment Verification Commands

```bash
Get-DkimSigningConfig | Format-Table Domain, Enabled, Status
Resolve-DnsName -Name _dmarc.<domain> -Type TXT
Run governance audit scripts to verify external sharing locks & inactive license report
```

## Deployment Gotchas & Lessons Learned

- Move DMARC from `p=none` to `p=quarantine` only after two weeks of aggregate XML report review so marketing relays and ERP SMTP senders are properly DKIM-signed first.

## KSA & Egypt Multi-Site Topology & IP Plan

![exchange-online-m365-security-ops Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
