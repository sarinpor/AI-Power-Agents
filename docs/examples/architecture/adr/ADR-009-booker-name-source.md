# ADR-009: Source of the booker name (FR-007)

| Field | Value |
|---|---|
| Status | Proposed — blocked by Q-025 |
| Date | 2026-11-30 |
| Drivers | DR-12 (FR-007, DATA-001, INT-001), Q-016 (personal data classification), Q-013 |
| Supersedes | — |

## Context

FR-007 shows the booker name to a Facility Admin, but DATA-001 holds only `employee_id`, and no DATA entity or INT supplies names (Q-025, blocking for US-014). The answer changes the data model and integrations, and adds personal data to the admin view. Q-016 (classification and legal basis of DATA-001) is open.

## Options

| Criterion | Option A: Store a user profile (id, display name) taken from the Entra ID token at each sign-in | Option B: Look up names live from Microsoft Graph when the view opens | Option C: Other (customer HR feed) |
|---|---|---|---|
| FR-007 shows name | Yes, for anyone who has signed in (every booker has) | Yes | Yes |
| New integration (INT) | None: reuses INT-001 | New INT-002 with a Graph application permission and a timeout/retry design | New INT |
| Personal data held | A new DATA entity (needs classification, retention and purge) | None stored, but name is fetched and shown | Stored or fetched |
| Availability dependence | None for the view | View depends on Graph | Depends on the feed |
| Operating effort | Low | Med | High |
| Cost tier | $ | $ | $$ |
| Lock-in | Low | Low | Low |
| Delivery effort | Low | Med | High |

## Recommendation

**Option A, pending Q-025.** It adds no integration and no Graph permission with tenant-wide read rights (a least-privilege gain). The `UserProfile` entity is minimal (id, display name, last sign-in) and appears in the data model as ⚠ Conditional on Q-025. Its retention follows Q-016 (⚠ Assumed: remove or anonymise when the user has no bookings left within retention).

**Revisit if:** the customer chooses Option B or C, or names must stay current without a sign-in.

## Consequences

- Positive: no new external dependency.
- Negative / risks: names may be stale until the next sign-in; a new personal-data entity must be justified.
- Follow-up: Q-025, Q-016, Q-013 (do employees see names?).

## Design Under Each Answer to Q-025

| Answer | Design Change |
|---|---|
| A: store from sign-in | Add table `user_profile`; name is saved on each login; Admin View joins to it; purge with Booking retention; TC-061 can be built. |
| B: live from Graph | Add INT-002 (client credentials via managed identity, least-privilege permission, timeout and retry to be set); the Admin View degrades to showing the id if Graph fails; no `user_profile` table; cost and threat model updated (new flow, new trust boundary). |
| C: other | New integration or data design; re-run this ADR. |
