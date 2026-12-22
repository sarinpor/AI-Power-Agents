# ADR-011: Secrets and configuration

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-02 (OIDC client credentials), DR-03, Q-018 (missing NFR-SEC-003 may be secrets management), DR-04 |
| Supersedes | — |

## Context

The application needs: the Entra client secret or certificate, the database connection, and the session encryption keys. Business parameters (3 h maximum, 30-minute cut-off, 15-minute release) are fixed values per Q-014 option A (⚠ Assumed) but must not be scattered in code. Q-018 asks whether the missing NFR-SEC-003 was a secrets requirement.

## Options

| Criterion | Option A: Key Vault with managed identity; non-secret settings in app configuration | Option B: App settings only (secrets in platform settings) | Option C: Secrets in the pipeline or repository |
|---|---|---|---|
| Secrets out of code and pipeline | Yes | Partly (visible to anyone with portal access) | No |
| Database access without a password | Yes, if managed-identity database login is used | No | No |
| Rotation without redeploy | Yes | No | No |
| Operating effort | Low | Low | Low |
| Cost tier | $ (operations priced per 10,000, negligible) | $ | $ |
| Lock-in | Med | Low | Low |
| Delivery effort | Low | Low | Low |

## Recommendation

**Option A.** One Key Vault per environment, access by managed identity (least privilege: read secrets only). Prefer an Entra certificate or a managed-identity federated credential over a shared client secret, if the tenant policy allows (AQ-008). Business parameters are named configuration values with one default each, not hard-coded in several places.

**Revisit if:** the customer has an enterprise secret store (AQ-001).

## Consequences

- Positive: no secrets in source control or pipeline logs; rotation is a vault operation.
- Negative / risks: a vault outage affects start-up only (secrets cached in memory).
- Follow-up: Q-018, AQ-008.
