# ADR-013: Backup and recovery

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-14 (Q-019: no availability, RPO or RTO), DR-09 (DATA-001 retention), DR-04 |
| Supersedes | — |

## Context

There is no NFR for availability, backup/recovery or encryption (Q-019, SF-07). Per Golden Rule 3 the design uses no invented RPO/RTO. Backups must also respect retention: purged personal data should not be restorable indefinitely (Q-016).

## Options

| Criterion | Option A: Platform point-in-time recovery (PITR), single region, no zone redundancy | Option B: A plus zone-redundant database and app | Option C: A plus geo-redundant backup or cross-region replica |
|---|---|---|---|
| DR-14 RPO/RTO (none stated) | Platform default; actual values to be stated by Q-019 | Better availability | Disaster recovery |
| Driver ID for added complexity | Not needed | Needs an availability NFR (Q-019) | Needs an RPO/RTO NFR (Q-019) |
| Operating effort | Low | Low | Med |
| Cost tier | $ | $$ (not priced in this session) | $$$ |
| Lock-in | Low | Low | Low |
| Delivery effort | Low | Low | Med |

## Recommendation

**Option A** until Q-019 gives numbers. ⚠ Assumed (Q-019): a single-region, single-instance deployment is acceptable, an outage means the service is unavailable until the platform restores it, and the backup window is the platform default. A restore test is added to the delivery checklist so the real recovery time is known and can be compared with the Q-019 answer.

**Revisit if:** Q-019 sets a target (for example an availability percentage or RPO/RTO) that Option A does not meet. Then move to B or C and re-estimate cost.

## Consequences

- Positive: lowest cost.
- Negative / risks: unknown recovery objectives are a delivery risk; a regional outage means loss of service.
- Follow-up: Q-019; schedule a restore test in test.
