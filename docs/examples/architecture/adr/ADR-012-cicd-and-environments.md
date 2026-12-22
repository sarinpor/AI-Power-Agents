# ADR-012: CI/CD and environments

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-01 (load test in test environment, AC-US001-04), DR-02 (Entra test tenant, TC-034), DR-03 (automated authz tests, DoD-02), DR-14 |
| Supersedes | — |

## Context

The backlog needs: a test environment for the load test (AC-US001-04) and the Entra check (AC-US010-05), automated authorization tests (DoD-02), and a controllable clock for time-based tests (TC-011..013, TC-020, TC-047). The customer's source-control and pipeline tooling are unknown (AQ-003). No CON.

## Options

| Criterion | Option A: Three environments (dev, test/UAT, prod), one pipeline with infrastructure as code, approval gate before prod | Option B: Two environments (test, prod) | Option C: Manual deployment |
|---|---|---|---|
| Load test and Entra verification have a home | Yes (test) | Yes | Yes |
| Developer feedback | Shared dev for integration | No shared dev | Slow |
| Prod change control | Approval gate, same artifact promoted | Same | None |
| Operating effort | Low | Low | High |
| Cost tier | $$ (three small stacks, see COST-ESTIMATE) | $ | $ |
| Lock-in | Low (IaC in Bicep or Terraform, tooling per AQ-003) | Low | n/a |
| Delivery effort | Med | Low–Med | Low (and risky) |

## Recommendation

**Option A.** Build once, promote the same artifact. Pipeline stages: build, unit and authorization tests, deploy to dev, integration tests against the dev Entra test tenant, deploy to test (load test, UAT), manual approval, deploy to prod. Data: dev and test use synthetic data only; prod holds real data. Database migrations run from the pipeline with a dedicated migration role (T-028). The application reads time from a clock abstraction so tests can set it.

**Revisit if:** the customer wants to drop dev to save cost (about the dev stack in COST-ESTIMATE) and accepts developers working on local PostgreSQL with a shared test tenant.

## Consequences

- Positive: repeatable deployments; test evidence for NFR verification.
- Negative / risks: three environments cost more than two; Entra test tenant ownership is unknown (AQ-008).
- Follow-up: AQ-003, AQ-008.
