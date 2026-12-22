# Product Backlog — Meeting Room Booking (PRJ-DEMO)

| Field | Value |
|---|---|
| Generated from | `docs/examples/REQUIREMENTS.example.md` v0.3 (In Review) |
| Generated on | 2026-11-30 |
| Reviewed by (SA) | Demo SA — *pending until signed* |

> **DRAFT — based on unapproved requirements v0.3**
>
> **Not ready for development:** 5 blocking open questions remain (Q-003, Q-005, Q-009 on Must items; Q-010, Q-015 on Should items). See `OPEN-QUESTIONS.md`.

---

## Source Inventory & Structural Findings

| Type | IDs | Count |
|---|---|---|
| BO | BO-001, BO-002 | 2 |
| ACT | ACT-001, ACT-002 | 2 |
| FR | FR-001 … FR-006 | 6 (5 M, 1 S) |
| BRL | BRL-001 … BRL-004 | 4 |
| NFR | NFR-PERF-001, NFR-SEC-001, NFR-SEC-002, NFR-SEC-004, NFR-USA-001 | 5 (4 M, 1 S) |
| DATA | DATA-001, DATA-002 | 2 |
| INT | INT-001 | 1 |
| RPT / CON / ASM | — (sections absent) | 0 |

Structural findings:
- No duplicate IDs. Every FR has an actor and a priority. Every BRL is referenced by an FR. No reference to a non-existent ID.
- NFR-USA-001 has no target and no verification method → Q-015.
- No Glossary; no CON / ASM / RPT sections; section 1.1 missing; NFR-SEC-003 gap in numbering → Q-018.
- FR-004 and FR-005 are compound requirements → Q-004, Q-007 (stories split accordingly).
- ACT-002 mentions "policies" with no FR behind it → Q-011 (no story created).

**Status legend:** `Ready` = no open question affects it · `⚠ Assumed (Q-###)` = built on a stated assumption awaiting confirmation · `Blocked by Q-###` = cannot be finalised until the question is answered. In `traceability.csv` the status is given per test case.

---

## Definition of Done (applies to every story)

| # | Item | Source |
|---|---|---|
| DoD-01 | All ACs pass as automated or recorded manual tests | Release criteria |
| DoD-02 | Every page and API requires an authenticated company SSO session (Microsoft Entra ID, OIDC); an unauthenticated request receives no booking or room data | NFR-SEC-001, INT-001 (mechanism: US-010) |
| DoD-03 | Every booking change (create, cancel, check-in, release) and room change (create, edit, deactivate) writes an audit entry with user, timestamp and before/after values; entries are kept for 1 year | NFR-SEC-004 (mechanism: US-011; scope ⚠ Assumed Q-014) |
| DoD-04 | Booking records (contain `employee_id`) can be changed only by the owning employee or by the system's automatic release; booking retention follows US-012 | NFR-SEC-002, DATA-001 |

*Template items not carried over (no source ID in this SRS): code review / CI (NFR-MNT-001), secrets management (NFR-SEC-003), generic page p95 target (the only performance NFR is search-specific). See Q-018, Q-016.*

### NFR Handling

| NFR | Priority | Handling | Where | Verification TC |
|---|---|---|---|---|
| NFR-PERF-001 | M | Specific | AC-US001-08 | TC-008 (load test) |
| NFR-SEC-001 | M | Cross-cutting | DoD-02 + enabler US-010 | TC-043, TC-044 (config review), TC-048 |
| NFR-SEC-002 | M | Specific | Authorization ACs in US-002, US-003, US-005, US-007, US-008, US-009; role resolution AC-US010-02 | TC-016, TC-021, TC-028, TC-036, TC-039, TC-042, TC-045 |
| NFR-SEC-004 | M | Cross-cutting | DoD-03 + enabler US-011; specific AC-US006-04 for system release | TC-033, TC-049 – TC-052 (log inspection) |
| NFR-USA-001 | S | **Not handled** — no measurable target or verification method | — | — (Q-015) |

---

## Epic Overview

| Epic | Capability | Stories | Must | Should | Could |
|---|---|---|---|---|---|
| EP-00 | Platform & Non-Functional Enablers | 3 | 2 | 0 | 0 (US-012: priority not stated) |
| EP-01 | Find & Book Rooms | 2 | 2 | 0 | 0 |
| EP-02 | Manage My Bookings | 2 | 1 | 1 | 0 |
| EP-03 | Check-in & No-show Release | 2 | 2 | 0 | 0 |
| EP-04 | Room Administration | 3 | 3 | 0 | 0 |
| **Total** | | **12** | **10** | **1** | **0** |

### Standard test data (used by all stories)

| Item | Value |
|---|---|
| Employees (ACT-001) | E1001, E1002 |
| Facility Admin (ACT-002) | FA01 |
| Rooms (DATA-002) | Orchid — Floor 3, capacity 8, active · Lotus — Floor 3, capacity 4, active · Jasmine — Floor 4, capacity 10, active · Teak — Floor 4, capacity 12, **inactive** |
| Times | Office local time, single time zone (⚠ Assumed Q-001) |

---

## EP-01 — Find & Book Rooms

### US-001 — Search available rooms
**As an** Employee (ACT-001), **I want** to search rooms that are available for a date, time range and minimum capacity, **so that** I can find a suitable room and book in under 1 minute (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-001, BRL-002, NFR-PERF-001, DATA-002 | M | M | ⚠ Assumed (Q-001, Q-002, Q-016) |

**Acceptance Criteria**

```gherkin
AC-US001-01 (happy path)
  Given Orchid (capacity 8) and Lotus (capacity 4) are active and have no bookings on 2026-12-15
  When E1001 searches for 2026-12-15 14:00–15:00 with minimum capacity 6
  Then the result list contains Orchid and does not contain Lotus

AC-US001-02 (validation — capacity boundary)
  Given Orchid (capacity 8) has no bookings on 2026-12-15
  When E1001 searches for 2026-12-15 14:00–15:00 with minimum capacity 8
  Then Orchid is in the result list

AC-US001-03 (validation — BRL-002 overlap excluded)
  Given Jasmine (capacity 10) is booked on 2026-12-15 10:00–11:00 and Orchid has no bookings that day
  When E1001 searches for 2026-12-15 10:30–11:30 with minimum capacity 6
  Then the result list contains Orchid and does not contain Jasmine

AC-US001-04 (validation — BRL-002 back-to-back, ⚠ Assumed Q-002)
  Given Jasmine is booked on 2026-12-15 10:00–11:00
  When E1001 searches for 2026-12-15 11:00–12:00 with minimum capacity 6
  Then Jasmine is in the result list

AC-US001-05 (validation — inactive room, ⚠ Assumed Q-002)
  Given Teak (capacity 12) is inactive and has no bookings
  When E1001 searches for 2026-12-15 14:00–15:00 with minimum capacity 12
  Then Teak is not in the result list and the result list is empty

AC-US001-06 (validation — invalid time range, ⚠ Assumed Q-001)
  Given the current time is 2026-11-30 09:00
  When E1001 searches for 2026-12-15 with start 11:00 and end 10:00
  Then no result list is returned and a validation error identifying the time range is shown

AC-US001-07 (negative — no matching room)
  Given no active room has capacity 20 or more
  When E1001 searches for 2026-12-15 14:00–15:00 with minimum capacity 20
  Then an empty result is shown with a "no rooms available" indication

AC-US001-08 (performance — NFR-PERF-001, dataset ⚠ Assumed Q-016)
  Given 100 concurrent simulated employees each issuing room searches against the agreed baseline dataset
  When the load test runs at steady state
  Then the 95th-percentile search response time is below 800 ms
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-001 | AC-US001-01 | Functional | Sign in as E1001; search date/time/capacity | 2026-12-15 14:00–15:00, cap 6 | Orchid listed; Lotus absent | Y |
| TC-002 | AC-US001-02 | Functional | Search with capacity equal to room capacity | 2026-12-15 14:00–15:00, cap 8 | Orchid listed | Y |
| TC-003 | AC-US001-03 | Negative | Seed Jasmine booking; search overlapping range | Jasmine booked 10:00–11:00; search 10:30–11:30, cap 6 | Orchid listed; Jasmine absent | Y |
| TC-004 | AC-US001-04 | Functional | Seed Jasmine booking; search adjacent range | Jasmine booked 10:00–11:00; search 11:00–12:00, cap 6 | Jasmine listed | Y |
| TC-005 | AC-US001-05 | Negative | Search with capacity only Teak satisfies | 2026-12-15 14:00–15:00, cap 12 | Empty result; Teak absent | Y |
| TC-006 | AC-US001-06 | Negative | Search with end before start | 2026-12-15 11:00–10:00 | Validation error on time range; no results | Y |
| TC-007 | AC-US001-07 | Negative | Search with capacity above all rooms | cap 20 | Empty result with "no rooms available" indication | Y |
| TC-008 | AC-US001-08 | Performance | Run load test: 100 concurrent users, room search | Baseline dataset per Q-016 | p95 < 800 ms | Y |

**Notes / Assumptions:** ⚠ "Available" = active room with no overlapping booking; back-to-back allowed; cancelled/released bookings do not block (Q-002). End must be after start (Q-001). Load-test dataset to be agreed (Q-016).

---

### US-002 — Book an available room
**As an** Employee (ACT-001), **I want** to book an available room for a selected time slot, **so that** the room is reserved for my meeting in under 1 minute (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-002, BRL-001, BRL-002, DATA-001, NFR-SEC-002 | M | M | ⚠ Assumed (Q-001, Q-002) |

**Acceptance Criteria**

```gherkin
AC-US002-01 (happy path)
  Given Orchid has no bookings on 2026-12-15
  When E1001 books Orchid for 2026-12-15 10:00–11:00
  Then a booking for E1001, Orchid, 2026-12-15 10:00–11:00 is created and shown to E1001
  And Orchid is no longer returned by a search for 2026-12-15 10:00–11:00

AC-US002-02 (validation — BRL-001 boundary, exactly 4 hours)
  Given Orchid has no bookings on 2026-12-15
  When E1001 books Orchid for 2026-12-15 09:00–13:00
  Then the booking is created

AC-US002-03 (validation — BRL-001 exceeds 4 hours)
  Given Orchid has no bookings on 2026-12-15
  When E1001 books Orchid for 2026-12-15 09:00–13:30
  Then no booking is created and a message states that a booking cannot exceed 4 hours

AC-US002-04 (validation — BRL-002 overlap)
  Given E1002 has booked Orchid for 2026-12-15 10:00–11:00
  When E1001 books Orchid for 2026-12-15 10:30–11:30
  Then no booking is created and a message states the room is already booked for that time

AC-US002-05 (validation — BRL-002 simultaneous requests)
  Given Orchid has no bookings on 2026-12-15
  When E1001 and E1002 both submit a booking for Orchid 2026-12-15 14:00–15:00 at the same moment
  Then exactly one booking is created and the other request is rejected as overlapping

AC-US002-06 (validation — BRL-002 back-to-back, ⚠ Assumed Q-002)
  Given E1002 has booked Orchid for 2026-12-15 10:00–11:00
  When E1001 books Orchid for 2026-12-15 11:00–12:00
  Then the booking is created

AC-US002-07 (validation — start in the past, ⚠ Assumed Q-001)
  Given the current time is 2026-11-30 09:00
  When E1001 books Orchid for 2026-11-30 08:00–09:00
  Then no booking is created and a message states the start time must be in the future

AC-US002-08 (authorization — NFR-SEC-002)
  Given E1001 is signed in
  When E1001 submits a booking for Orchid 2026-12-15 15:00–16:00 with employee E1002 as the owner
  Then the request is denied (HTTP 403) and no booking is created
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-009 | AC-US002-01 | Functional | Book free room; then search same slot | Orchid, 2026-12-15 10:00–11:00 | Booking created for E1001; Orchid absent from search | Y |
| TC-010 | AC-US002-02 | Functional | Book exactly 4 h | 09:00–13:00 | Booking created | Y |
| TC-011 | AC-US002-03 | Negative | Book 4 h 30 min | 09:00–13:30 | Rejected, 4-hour message; no record | Y |
| TC-012 | AC-US002-04 | Negative | Seed booking; book overlapping slot | Seed 10:00–11:00; request 10:30–11:30 | Rejected, already-booked message | Y |
| TC-013 | AC-US002-05 | Negative | Fire two parallel booking requests | E1001 + E1002, 14:00–15:00 | Exactly 1 booking exists; 1 rejection | Y |
| TC-014 | AC-US002-06 | Functional | Seed booking; book adjacent slot | Seed 10:00–11:00; request 11:00–12:00 | Booking created | Y |
| TC-015 | AC-US002-07 | Negative | Book slot that started in the past | Now 2026-11-30 09:00; request 08:00–09:00 | Rejected, future-start message | Y |
| TC-016 | AC-US002-08 | Security | Call booking API as E1001 with owner E1002 | Orchid 15:00–16:00 | HTTP 403; no booking | Y |

**Notes / Assumptions:** ⚠ Q-001 (time rules), Q-002 (back-to-back). Message wording to be confirmed by UX; ACs check message meaning, not exact text.

---

## EP-02 — Manage My Bookings

### US-003 — Cancel my future booking
**As an** Employee (ACT-001), **I want** to cancel my own future booking, **so that** the room is freed for others and not left unused (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-003, BRL-003, DATA-001, NFR-SEC-002 | M | S | Blocked by Q-003; ⚠ Assumed (Q-002) |

**Acceptance Criteria**

```gherkin
AC-US003-01 (happy path, ⚠ Assumed Q-002 for room availability)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00 and the current time is 2026-12-14 16:00
  When E1001 cancels the booking
  Then the booking is shown as cancelled
  And Orchid is returned by a search for 2026-12-15 10:00–11:00 with minimum capacity 6

AC-US003-02 (validation — BRL-003 after cut-off) — Blocked by Q-003
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00 and the current time is later than the cut-off defined by Q-003
  When E1001 cancels the booking
  Then the cancellation is rejected and the booking remains active

AC-US003-03 (validation — BRL-003 exactly at cut-off) — Blocked by Q-003
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00 and the current time equals the cut-off defined by Q-003
  When E1001 cancels the booking
  Then the outcome matches the edge behaviour defined by Q-003

AC-US003-04 (validation — booking already started)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00 and the current time is 2026-12-15 10:05
  When E1001 cancels the booking
  Then the cancellation is rejected because the booking is no longer a future booking

AC-US003-05 (authorization — NFR-SEC-002)
  Given E1002 has a booking for Lotus on 2026-12-15 13:00–14:00
  When E1001 attempts to cancel E1002's booking
  Then the request is denied (HTTP 403) and E1002's booking is unchanged
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-017 | AC-US003-01 | Functional | Seed booking; set clock 1 day before; cancel; search | Orchid 2026-12-15 10:00–11:00; now 2026-12-14 16:00 | Cancelled; Orchid listed in search | Y |
| TC-018 | AC-US003-02 | Negative | Cancel after cut-off | TBD — Q-003 | Rejected; booking active | Y |
| TC-019 | AC-US003-03 | Negative | Cancel exactly at cut-off | TBD — Q-003 | TBD — Q-003 | Y |
| TC-020 | AC-US003-04 | Negative | Cancel after start | now 2026-12-15 10:05 | Rejected | Y |
| TC-021 | AC-US003-05 | Security | Call cancel API as E1001 on E1002's booking | Lotus 13:00–14:00 | HTTP 403; booking unchanged | Y |

**Notes / Assumptions:** Blocked — BRL-003 "shortly before" has no value (Q-003). AC-01 uses a time (1 day before) that is valid under every option offered.

---

### US-004 — Reminder before my meeting
**As an** Employee (ACT-001), **I want** to receive a reminder before my booked meeting, **so that** I do not miss the meeting and leave the room unused (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-006, DATA-001 | S | M | Blocked by Q-010 |

**Acceptance Criteria**

```gherkin
AC-US004-01 (happy path) — Blocked by Q-010
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00
  When the time reaches 10:00 minus the lead time defined by Q-010
  Then E1001 receives exactly one reminder, through the channel defined by Q-010, naming Orchid and the 10:00 start time

AC-US004-02 (negative — cancelled booking) — Blocked by Q-010
  Given E1001 cancelled the booking for Orchid on 2026-12-15 10:00–11:00 before the reminder time
  When the reminder time is reached
  Then no reminder is sent to E1001

AC-US004-03 (failure — delivery fails) — Blocked by Q-010
  Given the reminder channel defined by Q-010 is unavailable
  When the reminder for E1001's 10:00 booking is due
  Then the behaviour defined by Q-010 occurs and the booking itself is unaffected
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-022 | AC-US004-01 | Functional | Seed booking; advance clock to reminder time; check channel | TBD — Q-010 | One reminder received | Y |
| TC-023 | AC-US004-02 | Negative | Seed and cancel booking; advance clock | TBD — Q-010 | No reminder | Y |
| TC-024 | AC-US004-03 | Negative | Stub channel unavailable; advance clock | TBD — Q-010 | TBD — Q-010; booking unchanged | Y |

**Notes / Assumptions:** Blocked — lead time, channel, recipient and failure behaviour are undefined (Q-010). Any external channel needs a new INT entry.

---

## EP-03 — Check-in & No-show Release

### US-005 — Check in to my booking
**As an** Employee (ACT-001), **I want** to check in to my booking, **so that** the room is kept for my meeting and not released as a no-show (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-004 (check-in part), BRL-004, DATA-001, NFR-SEC-002 | M | S | Blocked by Q-005; ⚠ Assumed (Q-004, Q-006) |

**Acceptance Criteria**

```gherkin
AC-US005-01 (happy path)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00
  When E1001 checks in at 2026-12-15 10:05
  Then the booking records check-in time 10:05 and is not released at 10:15

AC-US005-02 (validation — BRL-004 after deadline)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00 with no check-in, released at 10:15
  When E1001 tries to check in at 10:16
  Then the check-in is rejected and the booking remains released

AC-US005-03 (validation — BRL-004 exactly at deadline, ⚠ Assumed Q-006)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00 with no check-in
  When E1001 checks in at exactly 10:15:00
  Then the check-in is accepted and the booking is not released

AC-US005-04 (validation — too early) — Blocked by Q-005
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00
  When E1001 tries to check in earlier than the check-in opening time defined by Q-005
  Then the check-in is rejected and no check-in time is recorded

AC-US005-05 (authorization — NFR-SEC-002) — Blocked by Q-005
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00
  When E1002 tries to check in to E1001's booking at 10:05
  Then the outcome matches the rule defined by Q-005 (booker-only → HTTP 403, no check-in recorded)
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-025 | AC-US005-01 | Functional | Seed booking; set clock 10:05; check in; advance to 10:16 | Orchid 10:00–11:00 | Check-in 10:05 stored; not released | Y |
| TC-026 | AC-US005-02 | Negative | Seed booking; advance to 10:16; check in | Orchid 10:00–11:00 | Rejected; still released | Y |
| TC-027 | AC-US005-03 | Functional | Seed booking; set clock 10:15:00; check in | Orchid 10:00–11:00 | Accepted; not released | Y |
| TC-028 | AC-US005-05 | Security | Check in as E1002 on E1001's booking | 10:05 | TBD — Q-005 | Y |
| TC-029 | AC-US005-04 | Negative | Check in before window opens | TBD — Q-005 | Rejected; no check-in stored | Y |

**Notes / Assumptions:** Blocked — check-in opening time, who may check in (conflict between BRL-004 "nobody" and NFR-SEC-002), and check-in channel are undefined (Q-005). FR-004 split into check-in (US-005) and release (US-006) pending approval (Q-004).

---

### US-006 — Automatically release unattended bookings
**As an** Employee (ACT-001) looking for a room, **I want** rooms whose booker did not check in to be released automatically, **so that** unused bookings do not block rooms (BO-002).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-004 (release part), BRL-004, DATA-001, NFR-SEC-004 | M | M | ⚠ Assumed (Q-004, Q-006, Q-014) |

**Acceptance Criteria**

```gherkin
AC-US006-01 (happy path, ⚠ Assumed Q-006 for remaining-time availability)
  Given E1001 has a booking for Jasmine on 2026-12-15 10:00–11:00 and nobody has checked in
  When the time passes 2026-12-15 10:15:00
  Then the booking is shown as released
  And Jasmine is returned by a search for 2026-12-15 10:20–11:00 with minimum capacity 6

AC-US006-02 (validation — BRL-004 checked in, not released)
  Given E1001 has a booking for Jasmine on 2026-12-15 10:00–11:00 and checked in at 10:10
  When the time passes 2026-12-15 10:15:00
  Then the booking is not released and Jasmine is not returned by a search for 10:20–11:00

AC-US006-03 (validation — BRL-004 before deadline)
  Given E1001 has a booking for Jasmine on 2026-12-15 10:00–11:00 and nobody has checked in
  When the time is 2026-12-15 10:14
  Then the booking is not released

AC-US006-04 (audit — NFR-SEC-004, ⚠ Assumed Q-014)
  Given E1001's booking for Jasmine 2026-12-15 10:00–11:00 was released at 10:15
  When the audit log is inspected
  Then an entry exists with user "system", timestamp 2026-12-15 10:15, and the booking state before (booked) and after (released)
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-030 | AC-US006-01 | Functional | Seed booking, no check-in; advance clock to 10:15:01; search | Jasmine 10:00–11:00 | Released; Jasmine listed for 10:20–11:00 | Y |
| TC-031 | AC-US006-02 | Negative | Seed booking; check in 10:10; advance to 10:15:01 | Jasmine 10:00–11:00 | Not released | Y |
| TC-032 | AC-US006-03 | Negative | Seed booking, no check-in; set clock 10:14 | Jasmine 10:00–11:00 | Not released | Y |
| TC-033 | AC-US006-04 | Security | Trigger release; inspect audit log | Jasmine 10:00–11:00 | Entry: user system, 10:15, before/after | Y |

**Notes / Assumptions:** ⚠ Release latency after 10:15 and booker notification undefined (Q-006). Audit of system actions assumed (Q-014).

---

## EP-04 — Room Administration

### US-007 — Create a room
**As a** Facility Admin (ACT-002), **I want** to create a room with its name, floor, capacity and equipment, **so that** employees can find and book it (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-005 (create), DATA-002, NFR-SEC-002 | M | S | ⚠ Assumed (Q-007, Q-008) |

**Acceptance Criteria**

```gherkin
AC-US007-01 (happy path)
  Given no room named "Banyan" exists
  When FA01 creates room "Banyan", floor 5, capacity 6, equipment "TV, whiteboard"
  Then Banyan is saved as active
  And Banyan is returned by a search for 2026-12-15 10:00–11:00 with minimum capacity 6

AC-US007-02 (validation — required fields, ⚠ Assumed Q-008)
  Given FA01 is on room creation
  When FA01 submits name "Banyan", floor 5, capacity 0
  Then no room is created and a validation error identifies the capacity field

AC-US007-03 (authorization — NFR-SEC-002)
  Given E1001 is signed in as an Employee
  When E1001 submits a request to create room "Banyan"
  Then the request is denied (HTTP 403) and no room is created
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-034 | AC-US007-01 | Functional | Create room as FA01; search as E1001 | Banyan, floor 5, cap 6, TV, whiteboard | Room active; listed in search | Y |
| TC-035 | AC-US007-02 | Negative | Create room with capacity 0 | Banyan, floor 5, cap 0 | Rejected; capacity error | Y |
| TC-036 | AC-US007-03 | Security | Call create-room API as E1001 | Banyan | HTTP 403; no room | Y |

**Notes / Assumptions:** ⚠ Attribute list = DATA-002 ("etc." unresolved); capacity ≥ 1 assumed (Q-008).

---

### US-008 — Edit a room
**As a** Facility Admin (ACT-002), **I want** to edit a room's details, **so that** employees search against correct room information (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-005 (edit), DATA-002, NFR-SEC-002 | M | S | ⚠ Assumed (Q-007, Q-008) |

**Acceptance Criteria**

```gherkin
AC-US008-01 (happy path)
  Given Orchid has capacity 8
  When FA01 changes Orchid's capacity to 10
  Then Orchid shows capacity 10
  And Orchid is returned by a search for 2026-12-15 14:00–15:00 with minimum capacity 10

AC-US008-02 (validation — ⚠ Assumed Q-008)
  Given Orchid has capacity 8
  When FA01 changes Orchid's capacity to 0
  Then the change is rejected with a validation error on capacity and Orchid keeps capacity 8

AC-US008-03 (authorization — NFR-SEC-002)
  Given E1001 is signed in as an Employee
  When E1001 submits a request to change Orchid's capacity to 10
  Then the request is denied (HTTP 403) and Orchid keeps capacity 8
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-037 | AC-US008-01 | Functional | Edit capacity as FA01; search | Orchid 8 → 10 | Capacity 10; listed for cap 10 | Y |
| TC-038 | AC-US008-02 | Negative | Edit capacity to 0 | Orchid 8 → 0 | Rejected; stays 8 | Y |
| TC-039 | AC-US008-03 | Security | Call edit-room API as E1001 | Orchid 8 → 10 | HTTP 403; stays 8 | Y |

**Notes / Assumptions:** ⚠ Q-008 validation rules.

---

### US-009 — Deactivate a room
**As a** Facility Admin (ACT-002), **I want** to deactivate a room, **so that** employees can no longer book a room that is out of use (BO-001).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-005 (deactivate), DATA-002, NFR-SEC-002 | M | S | Blocked by Q-009 |

**Acceptance Criteria**

```gherkin
AC-US009-01 (happy path)
  Given Lotus is active and has no future bookings
  When FA01 deactivates Lotus
  Then Lotus is shown as inactive
  And Lotus is not returned by a search for 2026-12-15 14:00–15:00 with minimum capacity 4
  And a booking attempt by E1001 for Lotus 2026-12-15 14:00–15:00 is rejected

AC-US009-02 (failure — room has future bookings) — Blocked by Q-009
  Given Lotus has a booking by E1001 for 2026-12-15 13:00–14:00
  When FA01 deactivates Lotus
  Then the outcome defined by Q-009 occurs (block / auto-cancel and notify / keep existing bookings)

AC-US009-03 (authorization — NFR-SEC-002)
  Given E1001 is signed in as an Employee
  When E1001 submits a request to deactivate Lotus
  Then the request is denied (HTTP 403) and Lotus stays active
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-040 | AC-US009-01 | Functional | Deactivate as FA01; search; try booking | Lotus, no bookings | Inactive; not listed; booking rejected | Y |
| TC-041 | AC-US009-02 | Negative | Seed booking; deactivate | Lotus 13:00–14:00 booking | TBD — Q-009 | Y |
| TC-042 | AC-US009-03 | Security | Call deactivate API as E1001 | Lotus | HTTP 403; stays active | Y |

**Notes / Assumptions:** Blocked — behaviour for rooms with future bookings and reactivation undefined (Q-009).

---

## EP-00 — Platform & Non-Functional Enablers

### US-010 — Sign in with company SSO
**As an** Employee (ACT-001) or Facility Admin (ACT-002), **I want** to sign in with my company Microsoft Entra ID account, **so that** only company staff can use the booking system and each user acts under their own identity and role.

| Traces | Priority | Size | Status |
|---|---|---|---|
| NFR-SEC-001, INT-001, NFR-SEC-002 | M | M | ⚠ Assumed (Q-013) |

**Acceptance Criteria**

```gherkin
AC-US010-01 (happy path — INT-001 success)
  Given E1001 has an active Entra ID account and no session in the app
  When E1001 opens the app and completes Entra ID sign-in
  Then E1001 is returned to the app signed in as E1001 and can search rooms

AC-US010-02 (authorization — role resolution, ⚠ Assumed Q-013)
  Given FA01 holds the Facility Admin role and E1001 holds only the Employee role, as provided by the source defined in Q-013
  When each signs in
  Then FA01 can open room administration and E1001 receives HTTP 403 when opening room administration

AC-US010-03 (failure — INT-001 authentication error, ⚠ Assumed Q-013)
  Given E1001's Entra ID account is disabled and Entra ID returns an authentication error
  When E1001 completes the sign-in attempt
  Then no app session is created and an error page is shown with no booking or room data

AC-US010-04 (timeout — INT-001, ⚠ Assumed Q-013)
  Given Entra ID does not respond within the timeout defined by Q-013
  When E1001 attempts to sign in
  Then no app session is created and an error page with a retry option is shown

AC-US010-05 (negative — unauthenticated access)
  Given no user is signed in
  When a request is sent directly to the room search API for 2026-12-15 10:00–11:00
  Then the request is rejected (HTTP 401 or redirect to Entra ID sign-in) and no room data is returned
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-043 | AC-US010-01 | Functional | Open app; sign in via Entra ID test tenant | E1001 test account | Signed in as E1001; search works | Y |
| TC-044 | AC-US010-01 | Security | Config review of OIDC app registration and app config (verification method of NFR-SEC-001) | Entra ID app registration | SSO via Entra ID OIDC is the only login method | N |
| TC-045 | AC-US010-02 | Security | Sign in as FA01 and E1001; open room admin | FA01, E1001 | FA01 allowed; E1001 HTTP 403 | Y |
| TC-046 | AC-US010-03 | Negative | Sign in with disabled test account | Disabled account | No session; error page | Y |
| TC-047 | AC-US010-04 | Negative | Stub Entra ID to not respond; sign in | Timeout value per Q-013 | No session; error + retry | Y |
| TC-048 | AC-US010-05 | Security | Call search API without session | No token | HTTP 401 / redirect; no data | Y |

**Notes / Assumptions:** ⚠ Fail-closed on failure/timeout and role source from Entra ID are assumed (Q-013).

---

### US-011 — Audit log for booking and room changes
**As a** Facility Admin (ACT-002), **I want** every booking and room change recorded with who, when and before/after values, **so that** changes can be traced for 1 year.

| Traces | Priority | Size | Status |
|---|---|---|---|
| NFR-SEC-004 | M | M | ⚠ Assumed (Q-014) |

**Acceptance Criteria**

```gherkin
AC-US011-01 (happy path — booking created)
  Given Orchid has no bookings on 2026-12-15
  When E1001 books Orchid for 2026-12-15 10:00–11:00 at 2026-12-01 09:00
  Then an audit entry exists with user E1001, timestamp 2026-12-01 09:00, before = none, after = the new booking details

AC-US011-02 (booking cancelled)
  Given E1001 has a booking for Orchid on 2026-12-15 10:00–11:00
  When E1001 cancels it at 2026-12-02 11:00
  Then an audit entry exists with user E1001, timestamp 2026-12-02 11:00, before status booked, after status cancelled

AC-US011-03 (room changed)
  Given Orchid has capacity 8
  When FA01 changes Orchid's capacity to 10 at 2026-12-03 08:30
  Then an audit entry exists with user FA01, timestamp 2026-12-03 08:30, before capacity 8, after capacity 10

AC-US011-04 (retention — 1 year, ⚠ Assumed Q-014)
  Given an audit entry was written on 2025-12-01
  When the audit log is inspected on 2026-11-30
  Then the entry is still present and unchanged
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-049 | AC-US011-01 | Security | Create booking; inspect log | Orchid 2026-12-15 10:00–11:00 | Entry with user, time, before/after | Y |
| TC-050 | AC-US011-02 | Security | Cancel booking; inspect log | Same booking | Entry booked → cancelled | Y |
| TC-051 | AC-US011-03 | Security | Edit room capacity; inspect log | Orchid 8 → 10 | Entry 8 → 10 by FA01 | Y |
| TC-052 | AC-US011-04 | Security | Seed entry dated 2025-12-01; inspect on 2026-11-30 | Seeded entry | Entry present | N |

**Notes / Assumptions:** ⚠ Who may read the log, check-in/system actions in scope, and min-vs-exact retention unresolved (Q-014).

---

### US-012 — Booking data retention
**As a** Facility Admin (ACT-002), **I want** booking records kept for 2 years and then disposed of, **so that** booking data containing employee identities is not kept longer than stated.

| Traces | Priority | Size | Status |
|---|---|---|---|
| DATA-001 | — (not stated in SRS) | S | ⚠ Assumed (Q-017) |

**Acceptance Criteria**

```gherkin
AC-US012-01 (happy path — within retention)
  Given a booking by E1001 for Orchid ended on 2025-01-10 11:00
  When booking records are queried on 2026-11-30
  Then the booking is still retrievable with all its attributes

AC-US012-02 (end of retention, ⚠ Assumed Q-017)
  Given a booking by E1001 for Orchid ended on 2024-11-29 11:00
  When the retention process has run on 2026-11-30
  Then the booking can no longer be retrieved with E1001's employee_id (deleted or anonymised per Q-017)
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto |
|---|---|---|---|---|---|---|
| TC-053 | AC-US012-01 | Functional | Seed old booking; query | Ended 2025-01-10 | Retrievable | Y |
| TC-054 | AC-US012-02 | Functional | Seed booking > 2 years old; run retention; query | Ended 2024-11-29 | Not retrievable with employee_id | Y |

**Notes / Assumptions:** ⚠ Retention counted from booking end; disposal action (delete vs anonymise) and PII classification unresolved (Q-017). Actor for this story is assumed.

---

## Coverage Summary

| Source Type | Total | With Story | With Test Case | Uncovered |
|---|---|---|---|---|
| FR | 6 | 6 | 6 | 0 |
| BRL | 4 | 4 | 4 | 0 (BRL-003 negative case Blocked by Q-003) |
| NFR (Must) | 4 | 4 | 4 | 0 |
| NFR (Should) | 1 | 0 | 0 | 1 — NFR-USA-001 |
| INT | 1 | 1 | 1 (success TC-043, failure TC-046, timeout TC-047) | 0 |
| DATA | 2 | 2 | 2 | 0 |

Totals: 5 epics, 12 stories, 53 acceptance criteria, 54 test cases.

**Uncovered IDs:** NFR-USA-001 — "user-friendly" has no measurable target or verification method; no testable AC can be written (Q-015).

**Partially covered (blocked ACs / TCs):** FR-003/BRL-003 (Q-003), FR-004 check-in window and authorization (Q-005), FR-005 deactivation with future bookings (Q-009), FR-006 all ACs (Q-010).

**Open Questions:** 5 blocking, 13 non-blocking — see `OPEN-QUESTIONS.md`

---

## Deprecated Items

| ID | Reason | Change Request | Date |
|---|---|---|---|
| — | None (first generation) | — | — |
