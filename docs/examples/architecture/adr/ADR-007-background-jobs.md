# ADR-007: Background and scheduled jobs

| Field | Value |
|---|---|
| Status | Proposed — blocked by Q-002 |
| Date | 2026-11-30 |
| Drivers | DR-07 (BRL-004, FR-004, Q-002), DR-09 (DATA-001 2-year retention, Q-016), DR-04 (NFR-SEC-004 audit of system actions, Q-015) |
| Supersedes | — |

## Context

Time-based behaviour that needs a scheduler:
1. Release bookings with no check-in 15 minutes after start (BRL-004, AC-US005-01).
2. Purge bookings 2 years after the retention anchor (DATA-001, US-013).
3. Purge audit entries after the retention period, if Q-015 decides there is a deletion date (disabled until then).

Q-002 is open and blocking: release latency after start + 15 min (within 1 min or within 5 min), and whether a check-in at exactly start + 15:00 is accepted. Latency changes how often the release job must run. The boundary changes one comparison, used by both check-in and release. Load is tiny (a few jobs), so checklist §A points to the platform scheduler or an in-app job with a lock, not a broker.

## Options

| Criterion | Option A: In-app hosted jobs with a PostgreSQL advisory lock | Option B: Azure Functions timer triggers | Option C: Queue + worker (broker) |
|---|---|---|---|
| DR-07 release latency (Q-002: ≤ 1 or ≤ 5 min) | Yes: runs every 30 seconds (⚠ Assumed interval until Q-002) | Yes (minimum interval one minute is not enough for the 1-min option unless more frequent) | Yes, over-built |
| DR-09 purge | Yes (daily) | Yes | Over-built |
| DR-04 audit entry as SYSTEM | Same transaction code path as user actions | A second code path or shared library to deploy | Over-built |
| Checklist §A | Yes: "in-app job with a distributed lock" | Yes | Needs a driver ID: none |
| Operating effort | Low (needs Always On) | Med (second deployable) | High |
| Cost tier | $ (no extra resource) | $ (extra resource and storage) | $$ |
| Lock-in | Low | Med | Med |
| Delivery effort | Low | Med | High |

## Recommendation

**Option A.** A hosted job in the web app runs the release scan and the purge. Each run starts with `pg_try_advisory_lock`, so only one instance works at a time. Each run is idempotent (set-based UPDATE/DELETE with the audit write in the same transaction). Failures are logged and alerted (ADR-010). The App Service plan needs Always On.

The comparison "now ≥ start + 15 min and no check-in" lives in one function used by both the job and the check-in endpoint, so the Q-002 boundary decision changes one line.

**Revisit if:** the app is split into several services, the customer mandates a central scheduler, or job runtime grows beyond a few seconds.

## Consequences

- Positive: no new resource; same code path and audit for user and system actions.
- Negative / risks: if the web app is down, jobs do not run. Bookings then stay Confirmed until the next run, and a room may stay blocked.
- Follow-up: Q-002, Q-015, Q-016, AQ-010 (who is alerted).

## Design Under Each Answer to Q-002

| Answer | Design Change |
|---|---|
| Release latency A: within 1 min | Job interval 30 s (current default). |
| Release latency B: within 5 min | Job interval can be 1–2 min; no other change. |
| 10:15:00 inclusive (check-in accepted) | Release when now > start + 15:00; check-in accepted while now ≤ start + 15:00. |
| 10:15:00 exclusive (released) | Release when now ≥ start + 15:00; check-in rejected from start + 15:00. |
| Earliest check-in (start / 5 / 10 / 15 min before) | Only a check-in validation parameter in the Booking module. No job change. |
