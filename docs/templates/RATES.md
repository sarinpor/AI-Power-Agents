# Rates and Pricing Assumptions — Thailand

Copy this file to `docs/discovery/RATES.md` in each customer project. `/discovery` uses it to fill prices and effort in the proposal. Without it, the skill leaves placeholders.

> **These are starting points, not market facts.** Each figure is either cited or marked *proposed* (my judgement from the cited ranges). Replace them with your own numbers, then update them after every pilot using your real hours. Last reviewed: 2026-12-22.

| Field | Value |
|---|---|
| Currency | THB (Thai baht). Quote prices **excluding VAT**. |
| Valid for quotes issued until | {{set a date, e.g. 2027-06-30}} |
| Owner | {{your name}} |

## 1. Market reference points (for context, not for quoting)

| Reference | Figure | Source |
|---|---|---|
| Thai freelance developers | about USD 30–70 per hour | [Second Talent](https://www.secondtalent.com/cost-to-hire/thailand/) (vendor; says its figures are global ranges) |
| Thai agencies, mid / senior | about USD 75–125 / 105–175 per hour | same source, same caveat |
| Local developer rates by stack | about ฿300–3,500 per hour (e.g. Node.js ฿800–3,500, PHP ฿300–1,200) | [Second Talent rate cards](https://www.secondtalent.com/developer-rate-card/thailand/) |
| SME AI workflow automation | about USD 1,500–5,000 setup + 500–1,500 per month | [AlexCloudStar playbook](https://alexcloudstar.com/blog/ai-powered-agency-developer-playbook-2026/) |

## 2. Day rates (used to price effort)

| Role | Hourly | Day (8 h) | Basis |
|---|---|---|---|
| Solution designer (you): discovery, design, review, customer work | ฿1,500–3,000 | ฿12,000–24,000 | *Proposed*: upper half of local developer rates, below the vendor's agency figures |
| Technical reviewer (freelance senior dev / DevOps) | ฿1,000–2,500 | ฿8,000–20,000 | *Proposed*: local senior developer range |
| **Rate to quote with** | | **{{your choice, e.g. ฿15,000}}** | Pick one figure and keep it for the pilot |
| **Partner rate you pay** | | **{{agreed with partner}}** | |

## 3. Effort model (person-days, for estimating a Build)

No AI speed-up is assumed. Evidence on AI productivity for experienced developers is mixed, and review time is real. Change the multiplier only after pilots show your actual hours.

| Work item | Person-days | Notes |
|---|---|---|
| Project setup (repo, environments, pipeline, sign-in, roles) | 3–5 | Once per project |
| Simple screen with list, form and validation | 1–2 | per screen |
| Business rule with edge cases and tests | 0.5–1 | per rule (BRL) |
| Report or dashboard | 1–3 | per report |
| LINE OA messaging (send messages, templates) | 3–5 | Depends on the customer's LINE OA plan |
| Payment confirmation and auto-matching (e.g. PromptPay via bank or payment provider) | 5–10 | Depends on the provider's API; confirm before quoting |
| Other integration (accounting, e-commerce) | 3–8 | per system |
| Data migration from Excel or paper | 2–5 | Depends on data quality |
| UAT support and fixes | 10% of build | |
| Your review, verification and customer meetings | 20–30% of build | The human-gate cost; never zero |
| Deployment, runbook, handover | 2–4 | |
| **AI productivity multiplier** | **1.0** | Leave at 1.0 until you have pilot data |
| **Contingency** | **15–25%** | Higher when blocking questions are still open |

**Build price** = (sum of person-days × quote day rate) × (1 + contingency), rounded. Quote a fixed price for the signed scope only.

## 4. Discovery fee

| Size | Scope | Days of your time | Fee (excl. VAT) | Credit against Build |
|---|---|---|---|---|
| Small | 1 process, 3 sessions, 1 location | 3–4 | {{e.g. ฿30,000–45,000}} | 50% |
| Standard | 2–3 processes, 4 sessions, up to 2 locations | 5–7 | {{e.g. ฿50,000–80,000}} | 50% |

*Proposed* basis: your quote day rate × days. Keep Discovery at roughly 10–20% of the expected Build, so it doesn't scare off small customers.

## 5. Run retainer (monthly, excl. VAT and cloud)

| Plan | Includes | Response time (business hours) | Monthly fee | Minimum term |
|---|---|---|---|---|
| Basic | Hosting management, monitoring, backups, security updates, 1 h of small changes | Next business day | {{e.g. ฿8,000–15,000}} | 6 months |
| Standard | Basic + 4 h of changes, monthly report | 4 business hours for critical issues | {{e.g. ฿15,000–30,000}} | 12 months |
| Plus | Standard + 10 h of changes, quarterly review | 2 business hours for critical issues | {{e.g. ฿30,000–50,000}} | 12 months |

Extra hours beyond the plan: {{your hourly rate}}. Unused hours don't roll over. All fees are *proposed*: check them against the automation retainer range in section 1 and what your first customers accept.

## 6. Cloud running costs (passed through to the customer)

| Shape | Monthly estimate | Basis |
|---|---|---|
| Small web app, 3 environments (dev, test, prod), Azure Southeast Asia | about USD 137–225 for all three; prod alone about USD 90–151 | Sample architecture in this kit, priced from the official Azure Retail Prices API on 2026-11-30. 4 of 18 items were unpriced. |
| Same, without a separate dev environment | about one third less | Same estimate |

Re-price for every project from the provider's official calculator, and show cloud costs separately from your fees. The customer should own the cloud account or be billed at cost plus a stated handling fee: {{e.g. 0% or 10%}}.

## 7. Your own tool costs (for your margin, not quoted)

| Item | Monthly | Notes |
|---|---|---|
| AI tools (Claude Code etc.) | {{your plan's price}} | |
| Git hosting, test cloud account, domain | {{…}} | |
| Accounting software, insurance | {{…}} | |

## 8. Taxes and payment terms (confirm with your accountant)

| Item | Setting | Notes |
|---|---|---|
| VAT | 7%, **if** you are VAT-registered | Registration is generally required above 1.8 million baht turnover a year. Confirm with an accountant. |
| Withholding tax | Companies that pay you for services usually withhold 3% | Plan your cash flow and issue the right invoices and receipts. Confirm with an accountant. |
| Payment milestones (Build) | {{e.g. 30% at signing · 40% at UAT start · 30% at go-live}} | |
| Monthly payment option for Build | {{offer or not; if yes, the total premium, e.g. +10%}} | |
| Invoice terms | {{e.g. 15 or 30 days}} | |
| Quote validity | {{e.g. 30 days}} | |
| Warranty after go-live | {{e.g. 30–90 days, defects against the approved requirements only}} | |

## 9. Rules for using this file

- Prices are excluding VAT unless stated.
- Never quote below your partner's cost plus your review time.
- Update the effort model after every project from your real time log, and record the change below.

| Date | Change | Reason |
|---|---|---|
| 2026-12-22 | First version | Starting points before the first pilot |
