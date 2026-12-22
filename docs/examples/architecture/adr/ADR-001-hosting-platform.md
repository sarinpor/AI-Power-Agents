# ADR-001: Hosting platform

| Field | Value |
|---|---|
| Status | Proposed — blocked by AQ-001 |
| Date | 2026-11-30 |
| Drivers | DR-02 (NFR-SEC-001, INT-001), DR-13 (scale), DR-15 (no CON), DR-14 (Q-019) |
| Supersedes | — |

## Context

The SRS has no Constraints (CON) section, and Q-021 confirms that CON and ASM are still missing. So no hosting platform is mandated. Per Golden Rule 4 this is a decision to propose, and AQ-001 asks the customer whether a platform is mandated. The only platform signal is that sign-in uses Microsoft Entra ID (NFR-SEC-001, INT-001), so the customer already has an Azure AD tenant. Scale is small: 800 employees, 5 admins, and a load target of 100 concurrent users (NFR-PERF-001). One person on the customer side is likely to operate it (⚠ Assumed, AQ-010).

## Options

| Criterion | Option A: Azure (managed PaaS) | Option B: AWS (managed PaaS) | Option C: Customer on-prem / existing platform |
|---|---|---|---|
| DR-02 Entra ID OIDC works | Yes (same vendor, managed identities, shared tenant) | Yes (OIDC is cloud-neutral) | Yes (needs outbound HTTPS to Entra) |
| DR-13 / NFR-PERF-001 | Yes, PaaS sizes are ample | Yes | Depends on hardware, unknown |
| DR-15 no CON | Fits | Fits | Only if customer mandates it (AQ-001) |
| Operating effort | Low | Low | High (patching, backup, HA done by customer) |
| Cost tier | $ | $ | $$ (hidden ops cost) |
| Lock-in | Low–Med: app is a standard container-free web app plus PostgreSQL, so only IaC and managed-identity wiring are Azure-specific | Low–Med | Low |
| Delivery effort | Low: managed identity to Key Vault and PostgreSQL, same-tenant Entra registration | Med: extra cross-cloud trust for the Entra app registration and secrets | High |

## Recommendation

**Option A (Azure, region Southeast Asia, single region)** — it is the least-friction match for DR-02 because the identity provider is Microsoft, and it meets DR-13 with managed services and no cluster (Golden Rule 2). Prices in COST-ESTIMATE.md are Azure Southeast Asia prices (⚠ Assumed, AQ-001, AQ-002).

**Revisit if:** the customer mandates another cloud or on-prem (AQ-001), PDPA/data-residency advice requires a Thailand region (AQ-002), or the customer already has an enterprise landing zone with required networking and policies.

## Consequences

- Positive: minimal moving parts, managed identity between services, same-vendor identity.
- Negative / risks: all other ADRs and the cost estimate are written for Azure. If AQ-001 is answered differently they must be revisited. The application style (modular monolith, PostgreSQL, OIDC) is portable by design.
- Follow-up: AQ-001, AQ-002, AQ-004, AQ-010.

## Design Under Each Answer to AQ-001

| Answer | Design Change |
|---|---|
| No mandated platform | Proceed with Option A as written. |
| Azure mandated, with a customer landing zone | Same design. Network (ADR-012, ARCHITECTURE §9) and policy follow the landing zone; cost estimate re-run with their SKUs and discounts. |
| AWS mandated | App Service becomes a managed container or app service (for example Elastic Beanstalk or App Runner), PostgreSQL becomes RDS or Aurora PostgreSQL, Key Vault becomes Secrets Manager, Application Insights becomes CloudWatch. ADR-004, 006, 007, 010, 011, 013 change in detail; ADR-002, 003, 005, 008 do not. The Entra app registration stays in the customer tenant. |
| On-prem / customer VMs | Needs a PostgreSQL service, backup tooling, a job host and a secrets store. Add operating-effort and ownership questions. Cost estimate is replaced by sizing only. |
