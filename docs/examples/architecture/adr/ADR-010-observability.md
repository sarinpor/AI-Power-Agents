# ADR-010: Observability

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-01 (NFR-PERF-001 measurement), DR-07 (job failure must be visible), DR-04, DR-14 (Q-019) |
| Supersedes | — |

## Context

The team needs request timings (load test TC-004), job-failure alerts (BRL-004 job, purge job), and operational logs. No monitoring NFR exists (Q-019). The logs must not contain personal data such as names or employee ids in URLs or bodies (T-019, AQ-006). The customer's operations capacity is probably one person (AQ-010), so alerts must go to a defined person.

## Options

| Criterion | Option A: Platform-native (Application Insights workspace-based, Log Analytics, Azure Monitor alerts) | Option B: Third-party APM | Option C: Logs to files only |
|---|---|---|---|
| DR-01 p95 measurement | Yes | Yes | No |
| DR-07 job-failure alert | Yes (log alert) | Yes | No |
| Operating effort | Low | Med | High |
| Cost tier | $ (first 5 GB of ingestion priced at 0 in the price check; see COST-ESTIMATE) | $$ | $ |
| Lock-in | Med | Med | Low |
| Delivery effort | Low | Med | Low |

## Recommendation

**Option A.** Structured logs with a scrubbing filter (no names, no employee ids, no request bodies), the request id and the booking/room ids only. A shared workspace for all environments. Alerts: job did not complete within an expected window, error-rate rise, Entra sign-in failures, database connection failures. Alert recipients: AQ-010.

**Revisit if:** the customer has a corporate monitoring standard (AQ-001, AQ-010).

## Consequences

- Positive: no extra product to run.
- Negative / risks: log volume has a cost beyond the free grant, so sampling and level settings matter.
- Follow-up: AQ-006 (PII in logs NFR), AQ-010.
