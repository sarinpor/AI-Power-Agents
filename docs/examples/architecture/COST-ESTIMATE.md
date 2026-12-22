# Cloud Cost Estimate — Meeting Room Booking (PRJ-DEMO)

| Field | Value |
|---|---|
| Platform / Region | Azure, Southeast Asia (`southeastasia`) — ⚠ Assumed (AQ-001, AQ-002); no CON |
| Currency | USD |
| Pricing checked on | 2026-11-30 |
| Prices verified | 14 of 18 line items (4 marked TBV) |

> Indicative estimate for planning. Confirm with the provider's pricing calculator before quoting the customer.

**Source for all verified prices:** Azure Retail Prices API (official Microsoft pricing endpoint), `https://prices.azure.com/api/retail/prices`, queried 2026-11-30 with `currencyCode=USD`, `armRegionName=southeastasia` and a `serviceName` / `skuName` filter per resource (see column Source). Pay-as-you-go retail prices, 730 hours per month. The results were read through a page-reading tool, so re-check them in the Azure pricing calculator.

## 1. Sizing Assumptions

| # | Assumption | Basis |
|---|---|---|
| S-01 | 800 employees, 5 admins, 100 concurrent users in the load test; one App Service instance in prod | ACT-001, ACT-002, NFR-PERF-001; request rate not stated (AQ-009) |
| S-02 | Data is tiny (tens of MB per year at the Q-020 proposal of 50 rooms and 10,000 bookings), so storage is the minimum allocation: 32 GB per database (⚠ minimum size is a platform limit; verify in the calculator) | DATA-001, DATA-002, Q-020 |
| S-03 | Low = smallest sensible sizes: prod database 1 vCore burstable (B1MS), test and dev databases stopped outside 10 h × 22 working days = 220 h. Expected = prod database 2 vCore burstable (B2S), test and dev databases running 730 h | Sizing before load test (TC-004); to be confirmed |
| S-04 | App Service plans cannot be stopped to save money: all plans bill 730 h. Prod: Premium v3 P0v3 (Always On for jobs, ADR-007; slots and scale-out available). Test and dev: Basic B1 | ADR-002, ADR-007 |
| S-05 | Log Analytics ingestion ≈ 6 GB per month in total across environments (expected) and ≤ 5 GB (low); the API shows a 0-price first tier up to 5 GB, then 2.99 per GB | ADR-010 |
| S-06 | Backup storage is within the included allocation in the low case (⚠ assumed; verify); the expected case bills 5 GB | ADR-013 |
| S-07 | Key Vault operations: 10,000 (low) and 100,000 (expected) per environment per month | ADR-011 |
| S-08 | Outbound data transfer in prod ≈ 10 GB per month; private DNS zone one per environment (private database access, ARCHITECTURE §9) | AQ-004 |
| S-09 | Pay-as-you-go, no reservations, no savings plan, no dev/test pricing, one region, no zone redundancy | ADR-013 |

## 2. Line Items

| Env | Resource | SKU / Tier | Qty / Hours | Unit Price | Source (URL, date) | Monthly Low | Monthly Expected |
|---|---|---|---|---|---|---|---|
| prod | App Service plan, Linux | P0v3 | 730 h | 0.0915 per hour | prices.azure.com/api/retail/prices serviceName 'Azure App Service', skuName P0v3, Linux, Consumption, 2026-11-30 | 66.80 | 66.80 |
| prod | PostgreSQL Flexible Server compute | Low: B1MS; Expected: B2S | 730 h | 0.026 (B1MS) / 0.104 (B2S) per hour | same API, serviceName 'Azure Database for PostgreSQL', Burstable BS Series Compute, 2026-11-30 | 18.98 | 75.92 |
| prod | PostgreSQL storage | Storage | 32 GB | 0.138 per GB-month | same API, meterName 'Storage Data Stored', 2026-11-30 | 4.42 | 4.42 |
| prod | PostgreSQL backup storage | Backup Storage LRS | Low 0 GB / Expected 5 GB | 0.095 per GB-month | same API, 'Backup Storage LRS Data Stored', 2026-11-30 | 0.00 | 0.48 |
| prod | Key Vault operations | Standard | 10K / 100K ops | 0.03 per 10K operations | same API, serviceName 'Key Vault', Standard Operations, 2026-11-30 | 0.03 | 0.30 |
| prod | Log Analytics ingestion (shared by all environments) incl. Application Insights data | Analytics Logs | Low ≤ 5 GB / Expected 6 GB | 0 for the first 5 GB, then 2.99 per GB | same API, serviceName 'Log Analytics', 'Analytics Logs Data Ingestion', 2026-11-30 | 0.00 | 2.99 |
| prod | Outbound data transfer | Standard | ≈ 10 GB | TBV | — | TBV | TBV |
| prod | Private DNS zone | Private DNS | 1 zone | TBV | — | TBV | TBV |
| test | App Service plan, Linux | B1 | 730 h | 0.018 per hour | same API, skuName B1, Linux Basic, 2026-11-30 | 13.14 | 13.14 |
| test | PostgreSQL compute | Low: B1MS (220 h); Expected: B1MS (730 h) | 220 / 730 h | 0.026 per hour | same API, 2026-11-30 | 5.72 | 18.98 |
| test | PostgreSQL storage | Storage | 32 GB | 0.138 per GB-month | same API, 2026-11-30 | 4.42 | 4.42 |
| test | Key Vault operations | Standard | 10K / 100K ops | 0.03 per 10K | same API, 2026-11-30 | 0.03 | 0.30 |
| test | Private DNS zone | Private DNS | 1 zone | TBV | — | TBV | TBV |
| dev | App Service plan, Linux | B1 | 730 h | 0.018 per hour | same API, 2026-11-30 | 13.14 | 13.14 |
| dev | PostgreSQL compute | Low: B1MS (220 h); Expected: B1MS (730 h) | 220 / 730 h | 0.026 per hour | same API, 2026-11-30 | 5.72 | 18.98 |
| dev | PostgreSQL storage | Storage | 32 GB | 0.138 per GB-month | same API, 2026-11-30 | 4.42 | 4.42 |
| dev | Key Vault operations | Standard | 10K / 100K ops | 0.03 per 10K | same API, 2026-11-30 | 0.03 | 0.30 |
| dev | Private DNS zone | Private DNS | 1 zone | TBV | — | TBV | TBV |

Calculations: 730 × 0.0915 = 66.795; 730 × 0.026 = 18.98; 730 × 0.104 = 75.92; 220 × 0.026 = 5.72; 730 × 0.018 = 13.14; 32 × 0.138 = 4.416; 5 × 0.095 = 0.475; 1 GB × 2.99 = 2.99. Totals below use unrounded values. TBV lines (4) are excluded from the totals, so the real total is slightly higher.

## 3. Totals

| Environment | Monthly Low | Monthly Expected |
|---|---|---|
| prod | 90.22 | 150.90 |
| test | 23.31 | 36.84 |
| dev | 23.31 | 36.84 |
| **Total** | **136.83** | **224.57** |

Range: about USD 137 to USD 225 per month for all three environments, excluding the four TBV lines and the items in section 5. Prod only: about USD 90 to USD 151.

## 4. Top Cost Drivers & Alternatives

| Driver | Why It Costs | Cheaper Alternative | Trade-off |
|---|---|---|---|
| Prod PostgreSQL compute (expected 75.92 for B2S; B1MS is 18.98) | Two vCores for headroom at 100 concurrent users | Keep 1 vCore (B1MS) and scale up only if TC-004 misses p95 < 800 ms | Less headroom; burstable CPU credits can run out under sustained load |
| Prod App Service plan P0v3 (66.80) | Always On, slots, scale-out, more memory | Basic B1 for prod (13.14), saving about 53.66 per month | No deployment slots or autoscale; smaller memory; zone/scale options limited |
| Three environments (test + dev ≈ 46.62 low, 73.67 expected, about a third of the total) | Each runs its own plan, database and vault | Drop the shared dev stack; use local PostgreSQL and a shared Entra test tenant (ADR-012 revisit) | Fewer integration checks before test |

## 5. Not Included

- Microsoft Entra ID licences and the test tenant (customer tenant, AQ-008).
- Support plans, taxes, reservations or enterprise discounts; the customer's agreement may lower prices.
- Outbound data transfer, private DNS zones (TBV), and any private-endpoint, VPN or WAF cost if AQ-004 asks for corporate-network-only access.
- Zone redundancy, geo-redundant backup, replicas (no availability or RPO/RTO NFR: Q-019).
- Load-test tooling and any cloud load-testing service for TC-004.
- Delivery labour, CI/CD service fees (AQ-003), domain name and certificates (App Service managed certificate assumed).
- Higher log volume than S-05, and Microsoft Graph (only if Q-025 = B).
