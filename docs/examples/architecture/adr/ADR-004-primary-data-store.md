# ADR-004: Primary data store

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-06 (BRL-002 overlap under concurrency), DR-10 (BRL-005), DR-17 (FR-005 unique name), DR-09 (DATA-001 retention), DR-01 (NFR-PERF-001), DR-14 (Q-019) |
| Supersedes | — |

## Context

The data is small and relational: Room (DATA-002) and Booking (DATA-001), plus an audit table (NFR-SEC-004). Volume is not stated (Q-020; the question proposes 50 rooms and 10,000 bookings). The critical rule is that two bookings for the same room must never overlap, even when two requests arrive at the same instant (BRL-002, AC-US002-05). That needs a database-level guarantee, not only application checks.

## Options

| Criterion | Option A: Azure Database for PostgreSQL Flexible Server | Option B: Azure SQL Database | Option C: Cosmos DB / document store |
|---|---|---|---|
| DR-06 overlap guarantee | Native: exclusion constraint on (room, time range) | No native exclusion constraint; needs serializable transactions, locking or a slot table | No multi-document constraint; hard |
| DR-17 unique room name | Unique index | Unique index | Partial |
| DR-01 p95 at 100 users | Yes | Yes | Yes |
| Operating effort | Low (managed, PITR) | Low | Low |
| Cost tier | $ (burstable tier) | $$ (higher entry price, not priced in this session) | $$ |
| Lock-in | Low (open source, portable) | Med | High |
| Delivery effort | Low | Med | High |

## Recommendation

**Option A** — PostgreSQL gives the concurrency guarantee in one declarative constraint: `EXCLUDE USING gist (room_id WITH =, tstzrange(start_ts, end_ts, '[)') WITH &&) WHERE (status IN ('Confirmed','Checked-in'))`. It also gives the unique name index and transactional audit writes. Check that the extension needed for the constraint (btree_gist) is allowed on the chosen managed tier (delivery task).

**Revisit if:** the customer mandates SQL Server or Azure SQL (AQ-001, AQ-003). Then replace the exclusion constraint with a serializable-transaction or slot-table design and re-test TC-009.

## Consequences

- Positive: overlap safety does not depend on application code; PITR backup is a platform feature.
- Negative / risks: the half-open interval '[)' (back-to-back bookings allowed) and "Released/Cancelled free the slot" are ⚠ Assumed (Q-009). Room-name case sensitivity is open (Q-005): the assumption is exact match.
- Follow-up: Q-009, Q-005, Q-020, Q-016 (purge vs anonymise changes the purge job, not the store).
