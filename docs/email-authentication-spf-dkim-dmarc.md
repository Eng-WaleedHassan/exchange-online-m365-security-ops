# Email Authentication Rollout (SPF -> DKIM -> DMARC)
1. **SPF**: Publish `v=spf1 include:spf.protection.outlook.com -all` once all authorized relays are verified.
2. **DKIM**: Enable both `selector1` and `selector2` CNAME records in public DNS, then enable signing in Defender Portal.
3. **DMARC Progression**:
   - Week 1–2: `v=DMARC1; p=none; rua=mailto:dmarc@yourdomain.com;`
   - Week 3–4: `v=DMARC1; p=quarantine; pct=50; rua=mailto:dmarc@yourdomain.com;`
   - Production: `v=DMARC1; p=reject; rua=mailto:dmarc@yourdomain.com;`
