# Product Backlog — Meeting Room Booking (PRJ-DEMO)

| Field | Value |
|---|---|
| Generated from | `docs/examples/REQUIREMENTS.example.v0.4.md` v0.4 (Approved, 2026-11-30, CR-001) |
| Previous run | `docs/examples/REQUIREMENTS.example.md` v0.3 (In Review) |
| Generated on | 2026-11-30 |
| Reviewed by (SA) | Demo SA — *pending until signed* |

**Not ready for development:** 4 blocking questions are open (3 on Must items: Q-002, Q-012, Q-025; 1 on a Should item: Q-011). See `OPEN-QUESTIONS.md`.

**Conventions used in this backlog**
- Test users: E1001 Somchai (Employee, ACT-001), E2002 Nida (Employee, ACT-001), A001 Pim (Facility Admin, ACT-002).
- Test rooms: Orchid (floor 12, capacity 8), Lotus (floor 12, capacity 4), Jasmine (floor 14, capacity 10). All are active unless an AC says otherwise.
- Booking status labels (Confirmed, Checked-in, Cancelled, Released) are placeholders until Q-017 is answered. Tests check the state, not the label text.
- Audit logging (NFR-SEC-004), SSO (NFR-SEC-001) and role checks (NFR-SEC-002) apply to every story through the Definition of Done.

---

## Re-run Changes (v0.3 → v0.4, CR-001)

| SRS change | Backlog change |
|---|---|
| SRS status In Review → Approved | DRAFT banners removed. CSV `srs_version` = 0.4, `srs_status` = Approved. |
| BRL-001 maximum 4 h → 3 h | AC-US002-02 and AC-US002-03 updated in place to the SRS example (09:00–12:30 rejected, 09:00–12:00 accepted). TC-006, TC-007 updated. |
| BRL-003 cut-off = 30 min before start (answers Q-001) | AC-US003-02 now concrete (13:31 rejected); TC-012 Blocked → Ready. New AC-US003-05 / TC-049 (13:30 accepted). US-003 Blocked → Ready. Q-001 Answered. |
| FR-005 attribute list and field rules completed | AC-US007-01 equipment changed "TV screen" → "TV" (allowed list). New validation ACs AC-US007-03..08 (TC-050..055) and AC-US008-03..06 (TC-056..059). Q-005 partly answered. |
| New BRL-005: no deactivation while future bookings exist (answers Q-006, option C) | AC-US009-02 now concrete; TC-031 Blocked → Ready. New AC-US009-05 / TC-060. US-009 no longer blocked; still ⚠ Assumed (Q-006 remainder). |
| FR-006 reminders deprecated (out of scope) | US-006, AC-US006-01/02, TC-024/025 and epic EP-03 marked Deprecated (CR-001). Q-007 Closed. |
| New FR-007 admin daily booking view | New US-014 in EP-04 with AC-US014-01..04 / TC-061..064. New questions Q-024, Q-025. |
| — | New question Q-023 (BRL-005 scope and concurrency). |

---

## Structural Findings

| # | Finding | Affected IDs | Raised as |
|---|---|---|---|
| SF-01 | Gap in numbering: NFR-SEC-003 is missing | NFR-SEC-003 | Q-018 |
| SF-02 | NFR has no target and no verification method | NFR-USA-001 | Q-011 |
| SF-03 | Missing sections: Glossary, Constraints (CON), Assumptions (ASM), Reports (RPT). Section 1.1 is absent. | — | Q-017, Q-021, Q-022 |
| SF-04 | *Resolved in v0.4:* SRS status was "In Review" while every FR said "Approved". v0.4 is Approved (2026-11-30). | Document Control | Q-021 (partly answered) |
| SF-05 | *Resolved in v0.4:* FR-006 needed a delivery channel with no INT entry. FR-006 is deprecated by CR-001. | FR-006 | Q-007 (closed) |
| SF-06 | ACT-002 description mentions "policies" but no FR covers policy management | ACT-002 | Q-014 |
| SF-07 | No NFR at all for availability, backup/recovery, encryption or maintainability | NFR (category) | Q-019 |
| SF-08 | Compound FRs: FR-004 (check-in + auto-release) and FR-005 (create + edit + deactivate) | FR-004, FR-005 | Q-004 |
| SF-09 | INT-001 is not referenced by any FR or NFR ID. It is linked to NFR-SEC-001 by name only ("Azure AD (Entra ID) SSO"). | INT-001, NFR-SEC-001 | Info only |
| SF-10 | BO-001 and BO-002 success metrics have no report or data source | BO-001, BO-002 | Q-022 |
| SF-11 | FR-007 displays the "booker name", but no DATA entity holds an employee name (DATA-001 has only employee_id) and no INT is named as its source | FR-007, DATA-001 | Q-025 |
| SF-12 | FR-006 is kept in the SRS as a struck-through row with status "Deprecated (CR-001)" and priority "—". It is treated as deprecated and excluded from coverage counts. | FR-006 | Info only |
| — | Checks passed: no duplicate IDs. FR-001..007 and BRL-001..005 are contiguous. Every active FR has an actor and a priority. Every BRL is referenced by an FR (BRL-005 by FR-005). Every referenced ID exists. The v0.4 Change Log records CR-001. | — | — |

**Inventory:** BO 2 · ACT 2 · FR 7 (6 active, 1 deprecated) · BRL 5 · NFR 5 · DATA 2 · INT 1 · RPT 0 · CON 0 · ASM 0

---

## Definition of Done (applies to every story)

| # | Item | Source |
|---|---|---|
| DoD-01 | Every page and API requires an authenticated Entra ID (OIDC) session. Unauthenticated requests are redirected to sign-in and return no data. | NFR-SEC-001 |
| DoD-02 | Every role- or owner-restricted action is enforced server-side (Employee: own bookings only; Facility Admin: rooms and the daily booking view) and has an automated authorization test | NFR-SEC-002 |
| DoD-03 | Every create/update/cancel/deactivate on a booking or room writes an audit entry with user, timestamp and before/after values. Entries are kept for at least 1 year. | NFR-SEC-004 |

> The template's other example rows (release criteria, NFR-MNT-001, NFR-SEC-003, p95 response) were dropped because their source IDs are not in this SRS, or (NFR-PERF-001) because the requirement is specific to search, not cross-cutting.

---

## NFR Handling

| NFR ID | Priority | Handling | Covered In |
|---|---|---|---|
| NFR-PERF-001 | M | Specific AC | US-001 (AC-US001-04) |
| NFR-SEC-001 | M | Cross-cutting (DoD) + enabler | DoD-01, US-010 |
| NFR-SEC-002 | M | Cross-cutting (DoD) + enabler + specific authorization ACs | DoD-02, US-011; AC-US002-06, AC-US003-04, AC-US004-05, AC-US007-02, AC-US008-02, AC-US009-04, AC-US014-04 |
| NFR-SEC-004 | M | Cross-cutting (DoD) + enabler | DoD-03, US-012 |
| NFR-USA-001 | S | Uncovered — Q-011 | — |

---

## Epic Overview

| Epic | Capability | Stories | Must | Should | Could |
|---|---|---|---|---|---|
| EP-00 | Platform & Non-Functional Enablers | 4 (US-010..US-013) | 4 | 0 | 0 |
| EP-01 | Find & Book Rooms | 2 (US-001, US-002) | 2 | 0 | 0 |
| EP-02 | Manage Bookings & No-Show Release | 3 (US-003..US-005) | 3 | 0 | 0 |
| EP-03 | Meeting Reminders — **Deprecated (CR-001)** | 0 active (US-006 deprecated) | 0 | 0 | 0 |
| EP-04 | Room Administration | 4 (US-007..US-009, US-014) | 4 | 0 | 0 |
| **Total** | | **13 active** | **13** | **0** | **0** |

---

## EP-01 — Find & Book Rooms

### US-001 — Search available rooms
**As an** Employee (ACT-001), **I want** to search rooms that are free for a date, time range and minimum capacity, **so that** I can find a suitable room quickly (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-001, BRL-002, NFR-PERF-001, DATA-002 | M | M | Ready |

**Acceptance Criteria**

```gherkin
AC-US001-01 (happy path)
  Given Orchid (capacity 8), Lotus (capacity 4) and Jasmine (capacity 10) exist
    And Jasmine has a booking on 2026-12-15 10:00–11:00
  When E1001 searches for 2026-12-15 10:00–11:00 with minimum capacity 6
  Then the result list contains Orchid and no other room

AC-US001-02 (negative — no room matches)
  Given the only rooms are Orchid (8), Lotus (4) and Jasmine (10)
  When E1001 searches for 2026-12-15 10:00–11:00 with minimum capacity 12
  Then the result list is empty

AC-US001-03 (validation — BRL-002 overlap excludes room)
  Given Orchid has a booking on 2026-12-15 10:00–11:00
  When E1001 searches for 2026-12-15 10:30–11:30 with minimum capacity 2
  Then Orchid is not in the result list

AC-US001-04 (performance — NFR-PERF-001)
  Given 100 concurrent virtual users are each running room searches
  When the load test runs against the test environment
  Then the p95 room-search response time is below 800 ms
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-001 | AC-US001-01 | Functional | Seed rooms and the Jasmine booking; search | 2026-12-15 10:00–11:00, min 6 | Only Orchid listed | Y | Ready |
| TC-002 | AC-US001-02 | Negative | Search with min capacity 12 | 2026-12-15 10:00–11:00, min 12 | Empty list | Y | Ready |
| TC-003 | AC-US001-03 | Functional | Seed Orchid booking 10:00–11:00; search 10:30–11:30 | min 2 | Orchid absent | Y | Ready |
| TC-004 | AC-US001-04 | Performance | Load test with 100 concurrent users running search | Data volume and duration per Q-020 | p95 < 800 ms | Y | Ready |

**Notes / Assumptions:** Load-test data volume is not specified (Q-020, non-blocking). Time zone, granularity and booking horizon are open (Q-008); no ACs were written for unstated rules.

---

### US-002 — Book an available room
**As an** Employee (ACT-001), **I want** to book a free room for a chosen time slot, **so that** I have a confirmed room for my meeting in under a minute (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-002, BRL-001, BRL-002, DATA-001, NFR-SEC-002 | M | M | Ready |

**Acceptance Criteria**

```gherkin
AC-US002-01 (happy path)
  Given Orchid has no booking on 2026-12-15 10:00–11:00
  When E1001 books Orchid for 2026-12-15 10:00–11:00
  Then a booking exists with room Orchid, employee E1001, start 2026-12-15 10:00, end 11:00, status Confirmed
    And Orchid is not in the search results for 2026-12-15 10:00–11:00

AC-US002-02 (validation — BRL-001 over 3 hours)
  Given Orchid is free on 2026-12-15 all day
  When E1001 requests Orchid for 2026-12-15 09:00–12:30 (3 h 30 min)
  Then the request is rejected with an error message stating the 3-hour maximum
    And no booking is created

AC-US002-03 (boundary — BRL-001 exactly 3 hours)
  Given Orchid is free on 2026-12-15 all day
  When E1001 requests Orchid for 2026-12-15 09:00–12:00 (3 h 00 min)
  Then a booking is created with status Confirmed

AC-US002-04 (validation — BRL-002 overlap)
  Given E2002 has a booking for Orchid on 2026-12-15 10:00–11:00
  When E1001 requests Orchid for 2026-12-15 10:30–11:30
  Then the request is rejected with an error message that the room is already booked
    And no booking is created and E2002's booking is unchanged

AC-US002-05 (concurrency — BRL-002)
  Given Orchid is free on 2026-12-15 14:00–15:00
  When booking requests from E1001 and E2002 for Orchid 2026-12-15 14:00–15:00 arrive at the same instant
  Then exactly one booking exists for Orchid 14:00–15:00
    And the other requester receives a rejection

AC-US002-06 (authorization — NFR-SEC-002)
  Given E1001 is signed in
  When E1001 submits a booking for Orchid 2026-12-15 16:00–17:00 with E2002 as the booker
  Then the request is rejected with HTTP 403
    And no booking is created
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-005 | AC-US002-01 | Functional | Book; read booking; search same range | Orchid, 2026-12-15 10:00–11:00, E1001 | Booking stored with given values; Orchid absent from search | Y | Ready |
| TC-006 | AC-US002-02 | Negative | Submit 3 h 30 min booking | 09:00–12:30 | Rejected; 3-hour message; no record | Y | Ready |
| TC-007 | AC-US002-03 | Functional (boundary) | Submit 3 h 00 min booking | 09:00–12:00 | Booking Confirmed | Y | Ready |
| TC-008 | AC-US002-04 | Negative | Seed E2002 10:00–11:00; E1001 books 10:30–11:30 | Orchid | Rejected; no new record | Y | Ready |
| TC-009 | AC-US002-05 | Negative | Send 2 parallel booking requests | Orchid 14:00–15:00, E1001 + E2002 | Exactly 1 booking; 1 rejection | Y | Ready |
| TC-010 | AC-US002-06 | Security | As E1001, POST booking with booker E2002 | Orchid 16:00–17:00 | HTTP 403; no record | Y | Ready |

**Notes / Assumptions:** AC-US002-02/03 and TC-006/007 were updated in place for the BRL-001 change (4 h → 3 h, CR-001), using the SRS example values. The concurrency outcome follows directly from BRL-002. Q-010 asks whether a temporary hold is wanted instead (non-blocking). Back-to-back bookings are open (Q-009); no AC was written for them.

---

## EP-02 — Manage Bookings & No-Show Release

### US-003 — Cancel my future booking
**As an** Employee (ACT-001), **I want** to cancel my own future booking, **so that** the room is freed for others and isn't left unused (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-003, BRL-003, NFR-SEC-002 | M | S | Ready |

**Acceptance Criteria**

```gherkin
AC-US003-01 (happy path)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 14:00–15:00
    And the current time is 2026-12-13 09:00
  When E1001 cancels the booking
  Then the booking status is Cancelled
    And Orchid is in the search results for 2026-12-15 14:00–15:00

AC-US003-02 (validation — BRL-003 after the 30-minute cut-off)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 14:00–15:00
    And the current time is 2026-12-15 13:31
  When E1001 cancels the booking
  Then the request is rejected with an error message stating that cancellation closes 30 minutes before the start time
    And the booking status remains Confirmed

AC-US003-03 (negative — booking already started)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00
    And the current time is 2026-12-15 10:20
  When E1001 cancels the booking
  Then the request is rejected
    And the booking status is unchanged

AC-US003-04 (authorization — NFR-SEC-002)
  Given E2002 has a Confirmed booking for Lotus on 2026-12-15 14:00–15:00
  When E1001 cancels that booking
  Then the request is rejected with HTTP 403
    And the booking status remains Confirmed

AC-US003-05 (boundary — BRL-003 exactly 30 minutes before start)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 14:00–15:00
    And the current time is 2026-12-15 13:30
  When E1001 cancels the booking
  Then the booking status is Cancelled
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-011 | AC-US003-01 | Functional | Set clock 2026-12-13 09:00; cancel; search | Orchid 2026-12-15 14:00–15:00 | Cancelled; slot listed as free | Y | Ready |
| TC-012 | AC-US003-02 | Negative | Set clock 2026-12-15 13:31; cancel | Orchid 14:00–15:00 | Rejected with 30-minute message; still Confirmed | Y | Ready |
| TC-013 | AC-US003-03 | Negative | Set clock 10:20; cancel 10:00–11:00 booking | Orchid | Rejected; unchanged | Y | Ready |
| TC-014 | AC-US003-04 | Security | As E1001, cancel E2002's booking | Lotus 14:00–15:00 | HTTP 403; unchanged | Y | Ready |
| TC-049 | AC-US003-05 | Functional (boundary) | Set clock 2026-12-15 13:30; cancel | Orchid 14:00–15:00 | Cancelled | Y | Ready |

**Notes / Assumptions:** BRL-003 cut-off (30 min, cut-off minute inclusive) comes from SRS v0.4, answering Q-001. AC-US003-02 and TC-012 were updated in place; AC-US003-05 and TC-049 are new.

---

### US-004 — Check in to my booking
**As an** Employee (ACT-001), **I want** to check in to my booking when I arrive, **so that** my room is not released as a no-show (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-004, BRL-004, DATA-001, NFR-SEC-002 | M | S | Blocked by Q-002; ⚠ Assumed (Q-003) |

**Acceptance Criteria**

```gherkin
AC-US004-01 (happy path)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 10:00–11:00
    And the current time is 2026-12-15 10:05
  When E1001 checks in to the booking
  Then checked_in_at is 2026-12-15 10:05
    And the booking status is Checked-in

AC-US004-02 (validation — earliest check-in) — Blocked by Q-002
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 10:00–11:00
    And the current time is 1 minute before the earliest check-in time (TBD — Q-002)
  When E1001 checks in to the booking
  Then the request is rejected
    And checked_in_at stays empty

AC-US004-03 (negative — booking already released, BRL-004)
  Given E1001's booking for Orchid on 2026-12-15 10:00–11:00 was released at 10:15
    And the current time is 2026-12-15 10:20
  When E1001 checks in to the booking
  Then the request is rejected
    And the booking status remains Released

AC-US004-04 (boundary — BRL-004 at start + 15:00) — Blocked by Q-002
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 10:00–11:00 with no check-in
    And the current time is 2026-12-15 10:15:00
  When E1001 checks in to the booking
  Then the check-in is (TBD — Q-002: accepted or rejected)

AC-US004-05 (authorization — NFR-SEC-002) ⚠ Assumed (Q-003)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 10:00–11:00
    And the current time is 2026-12-15 10:05
  When E2002 checks in to E1001's booking
  Then the request is rejected with HTTP 403
    And checked_in_at stays empty
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-015 | AC-US004-01 | Functional | Set clock 10:05; check in | Orchid 10:00–11:00, E1001 | checked_in_at 10:05; Checked-in | Y | Ready |
| TC-016 | AC-US004-02 | Negative | Set clock before earliest check-in; check in | TBD — Q-002 | Rejected | Y | Blocked (Q-002) |
| TC-017 | AC-US004-03 | Negative | Let booking release; set clock 10:20; check in | Orchid 10:00–11:00 | Rejected; Released | Y | Ready |
| TC-018 | AC-US004-04 | Functional (boundary) | Set clock 10:15:00; check in | Orchid 10:00–11:00 | TBD — Q-002 | Y | Blocked (Q-002) |
| TC-019 | AC-US004-05 | Security | As E2002, check in to E1001's booking | Orchid 10:00–11:00 | HTTP 403 | Y | Assumed |

**Notes / Assumptions:** ⚠ Assumed: only the booker may check in (Q-003, option A, consistent with NFR-SEC-002). The 10:05 and 10:20 times are valid under every option offered in Q-002. The check-in method (button, room code) is open in Q-003 and not prescribed here. Unchanged in v0.4.

---

### US-005 — Release unattended bookings automatically
**As an** Employee (ACT-001) looking for a room, **I want** bookings nobody checked in to be released automatically, **so that** no-show rooms become bookable again (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-004, BRL-004, FR-002 | M | M | Blocked by Q-002 |

**Acceptance Criteria**

```gherkin
AC-US005-01 (happy path)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 10:00–11:00 with no check-in
  When the time reaches 2026-12-15 10:20
  Then the booking status is Released
    And Orchid is in the search results for 2026-12-15 10:20–11:00

AC-US005-02 (negative — checked-in booking is kept)
  Given E1001 checked in to the Orchid booking 2026-12-15 10:00–11:00 at 10:05
  When the time reaches 2026-12-15 10:20
  Then the booking status remains Checked-in

AC-US005-03 (timing — BRL-004 release latency) — Blocked by Q-002
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 10:00–11:00 with no check-in
  When the time reaches 2026-12-15 10:15 plus (TBD — Q-002)
  Then the booking status is Released

AC-US005-04 (released room can be rebooked — FR-002)
  Given E1001's Orchid booking 2026-12-15 10:00–11:00 was released at 10:15
    And the current time is 2026-12-15 10:25
  When E2002 books Orchid for 2026-12-15 10:30–11:00
  Then a booking for E2002 is created with status Confirmed
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-020 | AC-US005-01 | Functional | Seed booking; advance clock to 10:20; read status; search | Orchid 10:00–11:00 | Released; Orchid listed 10:20–11:00 | Y | Ready |
| TC-021 | AC-US005-02 | Negative | Check in 10:05; advance clock to 10:20 | Orchid 10:00–11:00 | Still Checked-in | Y | Ready |
| TC-022 | AC-US005-03 | Functional (timing) | Advance clock past 10:15; poll status | Latency TBD — Q-002 | Released by 10:15 + TBD | Y | Blocked (Q-002) |
| TC-023 | AC-US005-04 | Functional | After release, E2002 books 10:30–11:00 at 10:25 | Orchid | Booking Confirmed | Y | Ready |

**Notes / Assumptions:** 10:20 is later than every latency option in Q-002 (≤ 5 min), so AC-US005-01 is valid under each. Whether releases are audit-logged is open (Q-015). Unchanged in v0.4.

---

## EP-03 — Meeting Reminders — Deprecated (FR-006 removed from this release, CR-001)

### US-006 — Receive a reminder before my meeting — Deprecated (FR-006 removed from this release, CR-001)
*Kept for traceability only. Do not build or test. Meeting reminders are out of scope in SRS v0.4 §1.3 (moved to a later release).*

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-006 (Deprecated) | — (was S) | M | Deprecated (FR-006 removed, CR-001) |

**Acceptance Criteria (deprecated)**

```gherkin
AC-US006-01 (happy path) — Deprecated (CR-001)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 14:00–15:00
  When the time reaches 2026-12-15 14:00 minus (TBD — Q-007 lead time)
  Then E1001 receives a reminder via (TBD — Q-007 channel) naming Orchid and 2026-12-15 14:00–15:00

AC-US006-02 (negative — cancelled booking) — Deprecated (CR-001)
  Given E1001 cancelled the Orchid booking 2026-12-15 14:00–15:00 on 2026-12-14
  When the time reaches 2026-12-15 14:00 minus (TBD — Q-007 lead time)
  Then (TBD — Q-007: proposed "no reminder is sent to E1001")
```

**Test Cases (deprecated)**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-024 | AC-US006-01 | Functional | — | — | — | Y | Deprecated (CR-001) |
| TC-025 | AC-US006-02 | Negative | — | — | — | Y | Deprecated (CR-001) |

**Notes / Assumptions:** Q-007 is closed as no longer applicable. If reminders return in a later release, raise a new FR and new story IDs; do not reuse US-006.

---

## EP-04 — Room Administration

### US-007 — Create a room
**As a** Facility Admin (ACT-002), **I want** to add a room with its name, floor, capacity and equipment, **so that** employees can find and book it (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-005, DATA-002, NFR-SEC-002 | M | M | Ready |

**Acceptance Criteria**

```gherkin
AC-US007-01 (happy path)
  Given no room named Sakura exists
  When A001 creates a room with name "Sakura", floor 15, capacity 6, equipment "TV" and "whiteboard"
  Then room Sakura exists with floor 15, capacity 6, equipment TV and whiteboard, and active = true
    And Sakura is in the search results for 2026-12-15 10:00–11:00 with minimum capacity 6

AC-US007-02 (authorization — NFR-SEC-002)
  Given E1001 has only the Employee role
  When E1001 creates a room with name "Sakura", floor 15, capacity 6
  Then the request is rejected with HTTP 403
    And no room named Sakura exists

AC-US007-03 (validation — FR-005 required fields)
  Given no room named Sakura exists
  When A001 creates a room with name "Sakura", floor 15, capacity 6 but with <field> left empty
  Then the request is rejected with an error message naming <field> as required
    And no new room is created
  Examples: <field> = name, floor, capacity

AC-US007-04 (validation — FR-005 unique name)
  Given a room named Orchid exists
  When A001 creates a room with name "Orchid", floor 15, capacity 6
  Then the request is rejected with an error message that the name is already used
    And exactly one room named Orchid exists

AC-US007-05 (boundary — FR-005 capacity 1 and 50 accepted)
  Given no room named Sakura exists
  When A001 creates a room with name "Sakura", floor 15, capacity <capacity>
  Then room Sakura exists with capacity <capacity>
  Examples: <capacity> = 1, 50

AC-US007-06 (validation — FR-005 capacity outside 1–50 or not an integer)
  Given no room named Sakura exists
  When A001 creates a room with name "Sakura", floor 15, capacity <capacity>
  Then the request is rejected with an error message stating capacity must be a whole number from 1 to 50
    And no room named Sakura exists
  Examples: <capacity> = 0, 51, 6.5

AC-US007-07 (equipment — FR-005 zero or more of the allowed values)
  Given no room named Sakura exists
  When A001 creates a room with name "Sakura", floor 15, capacity 6, equipment <equipment>
  Then room Sakura exists with equipment <equipment>
  Examples: <equipment> = (none); TV, whiteboard, video conference

AC-US007-08 (validation — FR-005 equipment not in the allowed list)
  Given no room named Sakura exists
  When A001 creates a room with name "Sakura", floor 15, capacity 6, equipment "projector"
  Then the request is rejected with an error message listing the allowed equipment (TV, whiteboard, video conference)
    And no room named Sakura exists
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-026 | AC-US007-01 | Functional | As A001 create room; read room; search | Sakura, floor 15, cap 6, TV + whiteboard | Room stored and active; listed in search | Y | Ready |
| TC-027 | AC-US007-02 | Security | As E1001 create room | Sakura | HTTP 403; no room | Y | Ready |
| TC-050 | AC-US007-03 | Negative | Create room 3 times, each with one required field empty | name / floor / capacity empty | Rejected each time naming the field; no room | Y | Ready |
| TC-051 | AC-US007-04 | Negative | Create room named Orchid when Orchid exists | Orchid, floor 15, cap 6 | Rejected; one Orchid | Y | Ready |
| TC-052 | AC-US007-05 | Functional (boundary) | Create room with capacity 1; repeat with 50 | Sakura, floor 15 | Room created each time | Y | Ready |
| TC-053 | AC-US007-06 | Negative (boundary) | Create room with capacity 0, 51, 6.5 | Sakura, floor 15 | Rejected each time; no room | Y | Ready |
| TC-054 | AC-US007-07 | Functional | Create room with no equipment; repeat with all three items | Sakura, floor 15, cap 6 | Room stored with given equipment | Y | Ready |
| TC-055 | AC-US007-08 | Negative | Create room with equipment "projector" | Sakura, floor 15, cap 6 | Rejected; no room | Y | Ready |

**Notes / Assumptions:** Field rules come from FR-005 v0.4 (CR-001), which answered most of Q-005. AC-US007-01 test data changed from "TV screen" to "TV and whiteboard" to match the allowed list. Still open in Q-005 (non-blocking): floor value format, and whether name uniqueness is case-insensitive or includes deactivated rooms. AC-US007-04 uses an exact duplicate, which is rejected under every option.

---

### US-008 — Edit a room
**As a** Facility Admin (ACT-002), **I want** to change a room's details, **so that** search results reflect the real room (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-005, DATA-002, NFR-SEC-002 | M | S | Ready |

**Acceptance Criteria**

```gherkin
AC-US008-01 (happy path)
  Given Orchid has capacity 8
  When A001 changes Orchid's capacity to 12
  Then Orchid is in the search results for 2026-12-15 10:00–11:00 with minimum capacity 10

AC-US008-02 (authorization — NFR-SEC-002)
  Given E1001 has only the Employee role and Orchid has capacity 8
  When E1001 changes Orchid's capacity to 12
  Then the request is rejected with HTTP 403
    And Orchid's capacity remains 8

AC-US008-03 (validation — FR-005 required field cleared)
  Given Orchid has floor 12 and capacity 8
  When A001 saves Orchid with <field> left empty
  Then the request is rejected with an error message naming <field> as required
    And Orchid's name, floor and capacity are unchanged
  Examples: <field> = name, floor, capacity

AC-US008-04 (validation — FR-005 unique name)
  Given rooms named Orchid and Lotus exist
  When A001 renames Lotus to "Orchid"
  Then the request is rejected with an error message that the name is already used
    And the room is still named Lotus

AC-US008-05 (validation — FR-005 capacity outside 1–50)
  Given Orchid has capacity 8
  When A001 changes Orchid's capacity to <capacity>
  Then the request is rejected with an error message stating capacity must be a whole number from 1 to 50
    And Orchid's capacity remains 8
  Examples: <capacity> = 0, 51

AC-US008-06 (validation — FR-005 equipment not in the allowed list)
  Given Orchid has equipment TV
  When A001 changes Orchid's equipment to TV and "projector"
  Then the request is rejected with an error message listing the allowed equipment (TV, whiteboard, video conference)
    And Orchid's equipment remains TV
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-028 | AC-US008-01 | Functional | As A001 edit capacity; search min 10 | Orchid 8 → 12 | Orchid listed | Y | Ready |
| TC-029 | AC-US008-02 | Security | As E1001 edit capacity | Orchid 8 → 12 | HTTP 403; capacity 8 | Y | Ready |
| TC-056 | AC-US008-03 | Negative | Save Orchid 3 times, each with one required field empty | name / floor / capacity empty | Rejected each time; Orchid unchanged | Y | Ready |
| TC-057 | AC-US008-04 | Negative | Rename Lotus to Orchid | Lotus, Orchid | Rejected; still Lotus | Y | Ready |
| TC-058 | AC-US008-05 | Negative (boundary) | Edit capacity to 0, then 51 | Orchid cap 8 | Rejected each time; capacity 8 | Y | Ready |
| TC-059 | AC-US008-06 | Negative | Edit equipment to TV + projector | Orchid equipment TV | Rejected; equipment TV | Y | Ready |

**Notes / Assumptions:** FR-005 applies the same attribute rules to create and edit; AC-US008-03..06 are new in v0.4.

---

### US-009 — Deactivate a room
**As a** Facility Admin (ACT-002), **I want** to deactivate a room that is out of service, **so that** employees cannot book a room that cannot be used (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-005, BRL-005, DATA-002, FR-002, NFR-SEC-002 | M | S | ⚠ Assumed (Q-006) |

**Acceptance Criteria**

```gherkin
AC-US009-01 (happy path — no future bookings, BRL-005) ⚠ Assumed (Q-006)
  Given Orchid is active and has no bookings
  When A001 deactivates Orchid
  Then Orchid has active = false
    And Orchid is not in the search results for 2026-12-15 10:00–11:00 with minimum capacity 2

AC-US009-02 (validation — BRL-005 future bookings block deactivation)
  Given the current time is 2026-12-15 09:00
    And E1001 has a Confirmed booking for Orchid on 2026-12-20 10:00–11:00
    And E2002 has a Confirmed booking for Orchid on 2026-12-22 14:00–15:00
  When A001 deactivates Orchid
  Then the request is rejected with a message showing "2 future bookings"
    And Orchid has active = true
    And both bookings remain Confirmed

AC-US009-03 (negative — booking a deactivated room) ⚠ Assumed (Q-006)
  Given Orchid has active = false
  When E1001 requests Orchid for 2026-12-15 10:00–11:00
  Then the request is rejected
    And no booking is created

AC-US009-04 (authorization — NFR-SEC-002)
  Given E1001 has only the Employee role and Orchid is active
  When E1001 deactivates Orchid
  Then the request is rejected with HTTP 403
    And Orchid has active = true

AC-US009-05 (BRL-005 — past bookings do not block deactivation)
  Given the current time is 2026-12-15 09:00
    And Orchid's only booking is E1001's Checked-in booking on 2026-12-10 10:00–11:00
  When A001 deactivates Orchid
  Then Orchid has active = false
    And the 2026-12-10 booking record is unchanged
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-030 | AC-US009-01 | Functional | As A001 deactivate; search | Orchid, no bookings | active = false; absent from search | Y | Assumed |
| TC-031 | AC-US009-02 | Negative | Set clock 2026-12-15 09:00; seed 2 future bookings; deactivate | Orchid, 2026-12-20 10:00–11:00 (E1001), 2026-12-22 14:00–15:00 (E2002) | Rejected; "2 future bookings" shown; still active; bookings unchanged | Y | Ready |
| TC-032 | AC-US009-03 | Negative | Book deactivated room | Orchid, 2026-12-15 10:00–11:00 | Rejected; no record | Y | Assumed |
| TC-033 | AC-US009-04 | Security | As E1001 deactivate | Orchid | HTTP 403; still active | Y | Ready |
| TC-060 | AC-US009-05 | Functional | Set clock 2026-12-15 09:00; seed past booking; deactivate | Orchid, 2026-12-10 10:00–11:00 | active = false; past booking unchanged | Y | Ready |

**Notes / Assumptions:** BRL-005 (v0.4, CR-001) answers the blocking part of Q-006 (option C). ⚠ Assumed: a deactivated room is excluded from search and booking (Q-006 remainder, non-blocking). Reactivation is not in scope until Q-006 is fully answered. Whether in-progress, Cancelled or Released bookings count as "future bookings", and simultaneous booking and deactivation, are open in Q-023 (non-blocking); the ACs use bookings that give the same result under every option.

---

### US-014 — View a room's bookings for a day
**As a** Facility Admin (ACT-002), **I want** to see all bookings of a selected room on a selected date with time, booker name and status, **so that** I can see how the room is used and who to contact about it (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-007, DATA-001, NFR-SEC-002 | M | S | Blocked by Q-025; ⚠ Assumed (Q-024) |

**Acceptance Criteria**

```gherkin
AC-US014-01 (happy path — FR-007) — Blocked by Q-025
  Given E1001 (Somchai) has a Confirmed booking for Orchid on 2026-12-15 09:00–10:00
    And E2002 (Nida) has a Checked-in booking for Orchid on 2026-12-15 13:00–14:00
    And E1001 has a booking for Lotus on 2026-12-15 10:00–11:00
    And E2002 has a booking for Orchid on 2026-12-16 10:00–11:00
  When A001 views the bookings of Orchid for 2026-12-15
  Then exactly 2 bookings are listed: "09:00–10:00, Somchai, Confirmed" and "13:00–14:00, Nida, Checked-in"

AC-US014-02 (cancelled and released bookings are listed) ⚠ Assumed (Q-024)
  Given E1001 has a Cancelled booking for Orchid on 2026-12-15 15:00–16:00
    And E2002 has a Released booking for Orchid on 2026-12-15 10:00–11:00
  When A001 views the bookings of Orchid for 2026-12-15
  Then both bookings are listed, with status Cancelled and Released

AC-US014-03 (negative — no bookings on the date)
  Given Jasmine has no bookings on 2026-12-15
  When A001 views the bookings of Jasmine for 2026-12-15
  Then the list shows no bookings

AC-US014-04 (authorization — NFR-SEC-002)
  Given E1001 has only the Employee role
    And E2002 has a Confirmed booking for Orchid on 2026-12-15 13:00–14:00
  When E1001 requests the daily booking view of Orchid for 2026-12-15
  Then the request is rejected with HTTP 403
    And no booking data is returned
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-061 | AC-US014-01 | Functional | Seed 4 bookings; as A001 open Orchid for 2026-12-15 | Orchid, Lotus; 2026-12-15 and 2026-12-16 | Exactly 2 rows with time, name, status as stated | Y | Blocked (Q-025) |
| TC-062 | AC-US014-02 | Functional | Seed Cancelled and Released bookings; open view | Orchid 2026-12-15 | Both listed with their status | Y | Assumed |
| TC-063 | AC-US014-03 | Negative | Open view for Jasmine 2026-12-15 | No bookings | Empty list, no error | Y | Ready |
| TC-064 | AC-US014-04 | Security | As E1001 request the daily view | Orchid 2026-12-15 | HTTP 403; no data | Y | Ready |

**Notes / Assumptions:** New in v0.4 (FR-007, CR-001). Q-025 (blocking): DATA-001 holds no booker name and no source for names is defined; this changes the data model or integrations and adds personal data, so AC-US014-01 cannot be built until it is answered (its expected values are already concrete). ⚠ Assumed: "all bookings" includes Cancelled and Released bookings (Q-024, option A). The admin-only restriction follows from FR-007 naming only ACT-002 and NFR-SEC-002 being role-based; whether employees may see booker names is open in Q-013. Sort order is not stated (Q-024), so no AC checks it.

---

## EP-00 — Platform & Non-Functional Enablers

### US-010 — Sign in with company SSO
**As an** Employee (ACT-001) or Facility Admin (ACT-002), **I want** to sign in with my company Entra ID account, **so that** I can use the system without a separate password.

| Traces | Priority | Size | Status |
|---|---|---|---|
| NFR-SEC-001, INT-001 | M | M | Blocked by Q-012 |

**Acceptance Criteria**

```gherkin
AC-US010-01 (happy path — INT-001 success)
  Given E1001 has an active account in the company Entra ID tenant
  When E1001 completes Entra ID sign-in from the booking web app
  Then a session is created for E1001
    And the room search page is displayed

AC-US010-02 (authentication required — NFR-SEC-001)
  Given the browser has no session
  When the browser requests the room search page
  Then the browser is redirected to the Entra ID sign-in page
    And no room data is returned

AC-US010-03 (INT-001 failure) — Blocked by Q-012
  Given Entra ID returns an authentication error for E1001
  When the sign-in callback reaches the booking web app
  Then no session is created
    And the user sees (TBD — Q-012 error behaviour)

AC-US010-04 (INT-001 timeout) — Blocked by Q-012
  Given Entra ID does not respond
  When the sign-in request has waited (TBD — Q-012) seconds
  Then no session is created
    And the user sees (TBD — Q-012 error behaviour)

AC-US010-05 (verification — config review, NFR-SEC-001)
  Given the application is deployed to the test environment
  When a reviewer inspects the authentication configuration
  Then Entra ID via OIDC is the only enabled sign-in method
    And no local username/password login exists
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-034 | AC-US010-01 | Functional | Sign in through the Entra ID test tenant | Test account E1001 | Session created; search page shown | Y | Ready |
| TC-035 | AC-US010-02 | Security | Request the search page without a session | No cookie | Redirect to Entra ID; no data | Y | Ready |
| TC-036 | AC-US010-03 | Negative | Simulate Entra ID error response | Error callback | No session; TBD — Q-012 | Y | Blocked (Q-012) |
| TC-037 | AC-US010-04 | Negative | Block the Entra ID endpoint; sign in | Timeout TBD — Q-012 | No session; TBD — Q-012 | Y | Blocked (Q-012) |
| TC-038 | AC-US010-05 | Security | Review the auth configuration and login routes | Test environment config | Only Entra ID OIDC enabled | N | Ready |

---

### US-011 — Role-based access control
**As a** Facility Admin (ACT-002), **I want** room management limited to Facility Admins and each booking limited to its owner, **so that** rooms and bookings cannot be changed by the wrong person.

| Traces | Priority | Size | Status |
|---|---|---|---|
| NFR-SEC-002 | M | M | Ready |

**Acceptance Criteria**

```gherkin
AC-US011-01 (authorization — employee denied room administration)
  Given E1001 has only the Employee role
  When E1001 sends a <room action> request for Orchid
  Then the response is HTTP 403
    And Orchid is unchanged
  Examples: <room action> = create, edit, deactivate

AC-US011-02 (authorization — admin allowed room administration)
  Given A001 has the Facility Admin role and Orchid is on floor 12
  When A001 changes Orchid's floor to 13
  Then Orchid's floor is 13

AC-US011-03 (authorization — booking owner only)
  Given E2002 has a Confirmed booking for Lotus on 2026-12-15 14:00–15:00
  When E1001 sends a cancel request for that booking directly to the API
  Then the response is HTTP 403
    And the booking status remains Confirmed
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-039 | AC-US011-01 | Security | As E1001 call create, edit, deactivate room | Orchid | 403 for each; no change | Y | Ready |
| TC-040 | AC-US011-02 | Security | As A001 edit floor | Orchid 12 → 13 | Floor 13 saved | Y | Ready |
| TC-041 | AC-US011-03 | Security | As E1001 call cancel API on E2002's booking | Lotus 14:00–15:00 | 403; unchanged | Y | Ready |

**Notes / Assumptions:** The source of roles (Entra ID app roles or an in-app list), guest accounts and admin authority over bookings are open in Q-013 (non-blocking). The ACs only need "user has role X". The admin-only daily booking view is tested in AC-US014-04.

---

### US-012 — Audit logging of booking and room changes
**As a** Facility Admin (ACT-002), **I want** every booking and room change logged with who, when and before/after values, **so that** disputes and changes can be traced.

| Traces | Priority | Size | Status |
|---|---|---|---|
| NFR-SEC-004 | M | M | ⚠ Assumed (Q-015) |

**Acceptance Criteria**

```gherkin
AC-US012-01 (booking created)
  Given the system time is 2026-12-01 09:30:00
  When E1001 books Orchid for 2026-12-15 10:00–11:00
  Then an audit entry exists with user E1001, timestamp 2026-12-01 09:30:00, before = empty, after = Orchid 2026-12-15 10:00–11:00 Confirmed

AC-US012-02 (room edited)
  Given Orchid has capacity 8
  When A001 changes Orchid's capacity to 12
  Then an audit entry exists with user A001, before capacity 8, after capacity 12

AC-US012-03 (booking cancelled)
  Given E1001 has a Confirmed booking for Orchid on 2026-12-15 14:00–15:00
  When E1001 cancels it on 2026-12-13 09:00
  Then an audit entry exists with user E1001, timestamp 2026-12-13 09:00, before status Confirmed, after status Cancelled

AC-US012-04 (retention — 1 year)
  Given an audit entry was created on 2025-12-01
  When an auditor queries the audit log on 2026-11-30
  Then that entry is returned

AC-US012-05 (system action — auto-release) ⚠ Assumed (Q-015)
  Given E1001's Orchid booking 2026-12-15 10:00–11:00 has no check-in
  When the system releases it
  Then an audit entry exists with user "SYSTEM", before status Confirmed, after status Released
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-042 | AC-US012-01 | Functional (log inspection) | Fix clock; book; inspect log | Orchid 10:00–11:00, E1001 | Entry with user, time, before/after | Y | Ready |
| TC-043 | AC-US012-02 | Functional (log inspection) | Edit capacity; inspect log | Orchid 8 → 12, A001 | Entry with before 8 / after 12 | Y | Ready |
| TC-044 | AC-US012-03 | Functional (log inspection) | Cancel; inspect log | Orchid 14:00–15:00 | Entry Confirmed → Cancelled | Y | Ready |
| TC-045 | AC-US012-04 | Functional (retention) | Seed entry dated 2025-12-01; query on 2026-11-30 | 1 entry | Entry returned | Y | Ready |
| TC-046 | AC-US012-05 | Functional (log inspection) | Let booking auto-release; inspect log | Orchid 10:00–11:00 | Entry user SYSTEM, Confirmed → Released | Y | Assumed |

**Notes / Assumptions:** ⚠ Assumed: system-initiated releases are logged with user "SYSTEM" (Q-015). Whether entries are deleted after 1 year is open (Q-015); AC-US012-04 only tests the minimum.

---

### US-013 — Booking data retention
**As an** Employee (ACT-001), **I want** my booking records removed after the 2-year retention period, **so that** my personal data is not kept longer than required.

| Traces | Priority | Size | Status |
|---|---|---|---|
| DATA-001 | M (derived from FR-002) | S | ⚠ Assumed (Q-016) |

**Acceptance Criteria**

```gherkin
AC-US013-01 (expired booking removed) ⚠ Assumed (Q-016)
  Given a booking by E1001 created on 2024-11-20 and ended on 2024-11-28 11:00
  When the retention process runs on 2026-11-30
  Then the booking record no longer exists

AC-US013-02 (booking inside retention kept)
  Given a booking by E1001 created and ended on 2024-12-02
  When the retention process runs on 2026-11-30
  Then the booking record is still retrievable
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-047 | AC-US013-01 | Functional | Seed old booking; run retention on 2026-11-30 | Ended 2024-11-28 | Record deleted | Y | Assumed |
| TC-048 | AC-US013-02 | Negative | Seed recent booking; run retention on 2026-11-30 | Ended 2024-12-02 | Record kept | Y | Ready |

**Notes / Assumptions:** ⚠ Assumed: expired bookings are hard-deleted (Q-016). Test dates are valid whether retention counts from creation or booking end. Access control for DATA-001 personal data is covered by NFR-SEC-002 (US-011, DoD-02, AC-US014-04).

---

## Coverage Summary

| Source Type | Total | With Story | With Test Case | Uncovered |
|---|---|---|---|---|
| FR (active) | 6 | 6 | 6 | 0 |
| FR (deprecated) | 1 | — | — | — (FR-006, CR-001; excluded) |
| BRL | 5 | 5 | 5 | 0 |
| NFR (Must) | 4 | 4 | 4 | 0 |
| NFR (Should) | 1 | 0 | 0 | 1 |
| INT | 1 | 1 | 1 | 0 |
| DATA | 2 | 2 | 2 | 0 |

Some sources are covered only partly by Ready tests:
- BRL-004 / FR-004: earliest check-in, boundary and latency TCs Blocked (Q-002).
- INT-001 / NFR-SEC-001: failure and timeout TCs Blocked (Q-012).
- FR-007: happy-path TC Blocked (Q-025).

**Totals (active):** 4 epics, 13 stories, 62 ACs, 62 test cases (50 Ready, 6 Assumed, 6 Blocked).
**Deprecated:** 1 epic (EP-03), 1 story (US-006), 2 ACs, 2 test cases (TC-024, TC-025).

**Uncovered IDs:** NFR-USA-001 (Should) has no target and no verification method, so no AC can be written. Raised as Q-011.

**Open Questions:** 4 blocking, 19 non-blocking (23 open; Q-001 answered, Q-007 closed) — see `OPEN-QUESTIONS.md`

---

## Deprecated Items

| ID | Reason | Change Request | Date |
|---|---|---|---|
| EP-03 | Epic has no active stories: its only story US-006 is deprecated | CR-001 | 2026-11-30 |
| US-006 | FR-006 (meeting reminders) removed from this release and moved out of scope | CR-001 | 2026-11-30 |
| AC-US006-01, AC-US006-02 | Parent story US-006 deprecated | CR-001 | 2026-11-30 |
| TC-024, TC-025 | Parent ACs deprecated | CR-001 | 2026-11-30 |
