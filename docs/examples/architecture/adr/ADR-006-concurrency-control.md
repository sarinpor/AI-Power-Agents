# ADR-006: Concurrency control

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-06 (BRL-002, AC-US002-05), DR-10 (BRL-005, Q-023), DR-17 (FR-005 unique name) |
| Supersedes | — |

## Context

Three rules must hold when requests arrive at the same instant:
1. No two active bookings of one room may overlap (BRL-002, AC-US002-05, TC-009).
2. A room cannot be deactivated while it has future bookings (BRL-005), while someone may be booking it at that moment (Q-023, open, non-blocking).
3. Room names are unique (FR-005, AC-US007-04, AC-US008-04).

## Options

| Criterion | Option A: Database constraints plus a short row lock | Option B: Serializable transactions only | Option C: Application-level lock (in-memory or distributed) |
|---|---|---|---|
| DR-06 overlap | Exclusion constraint makes overlap impossible | Works, but retries needed and the rule lives in code | Fails with more than one app instance |
| DR-10 booking vs deactivation | Booking takes a shared lock on the room row; deactivation takes an exclusive lock and then counts future bookings | Retry on serialization failure | Same weakness as above |
| DR-17 unique name | Unique index | Unique index | Not sufficient |
| Operating effort | Low | Low | Med |
| Cost tier | $ | $ | $ (needs lock service) |
| Lock-in | Low | Low | Low |
| Delivery effort | Low | Med | Med |

## Recommendation

**Option A.**
- The constraint in ADR-004 rejects overlaps. The application translates the exclusion-violation error into "room already booked" for the loser of the race (AC-US002-04/05).
- Booking and deactivation lock the room row in the same order, so "whichever commits first wins" (Q-023 option A, ⚠ Assumed). Deactivation counts only Confirmed and Checked-in bookings that start in the future (⚠ Assumed, Q-023).
- Uniqueness uses a unique index. Case-insensitivity is not applied until Q-005 says so.

**Revisit if:** Q-023 or Q-009 are answered differently (for example a buffer between bookings requires a wider range in the constraint).

## Consequences

- Positive: correctness does not depend on the number of app instances; no extra infrastructure.
- Negative / risks: requires a PostgreSQL feature (ADR-004); edge ACs for Q-023 do not exist yet, so a test must be added when it is answered.
- Follow-up: Q-009, Q-023, Q-005.
