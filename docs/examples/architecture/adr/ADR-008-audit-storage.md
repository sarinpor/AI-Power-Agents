# ADR-008: Audit storage

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-04 (NFR-SEC-004), DR-03, Q-015 |
| Supersedes | — |

## Context

NFR-SEC-004: booking and room changes are logged with user, timestamp and before/after values, kept 1 year. The SRS asks for logging only. It does not require tamper resistance, but the audit log is a typical tampering target (STRIDE T/R). Q-015 is open and non-blocking: whether system actions (auto-release) are logged as "SYSTEM" (⚠ Assumed yes), whether 1 year is a minimum or a deletion date (⚠ Assumed minimum), and who may read the log.

## Options

| Criterion | Option A: Append-only table in the main database, written in the same transaction | Option B: Separate log store (for example Log Analytics) | Option C: Immutable (WORM) blob storage |
|---|---|---|---|
| DR-04 user, time, before/after | Yes, atomic with the change: no change without an entry | Async: an entry can be lost or the change can succeed without one | Async, complex to query |
| Tamper resistance | Medium: runtime DB role has INSERT/SELECT only; a trigger rejects UPDATE/DELETE; privileged DBA remains | Medium: platform RBAC | High |
| Queryable for "log inspection" TCs (TC-042..046) | Easy (SQL) | KQL | Hard |
| Operating effort | Low | Low | Med |
| Cost tier | $ | $ | $$ |
| Lock-in | Low | Med | Med |
| Delivery effort | Low | Med | High |

## Recommendation

**Option A.**
- Audit entries are written by the same transaction as the change, with the user from the validated session (or "SYSTEM" for jobs) and a database timestamp.
- The runtime database role cannot UPDATE or DELETE audit rows. A trigger enforces this. A separate retention role runs the (disabled until Q-015) purge.
- No stronger tamper resistance is added, because no requirement asks for it. AQ-005 recommends a new NFR on tamper-evidence. A hash-chain column or WORM export can be added if it is accepted.

**Revisit if:** AQ-005 requires tamper-evidence against administrators, or the customer wants audit exports to a SIEM.

## Consequences

- Positive: complete and consistent audit; simple tests; no extra resource.
- Negative / risks: a privileged database administrator could still alter entries (T-006, residual Medium). Audit rows hold personal data (employee id, before/after), so they are access-controlled and counted in the personal-data purge design.
- Follow-up: Q-015, AQ-005.
