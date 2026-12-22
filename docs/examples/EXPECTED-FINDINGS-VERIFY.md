# Answer Key — /verify-against-requirements on sample-app

Target: branch `feature/US-002-US-003-book-and-cancel` vs `main` in `docs/examples/sample-app/`.
Scope (from branch name and commits): US-002, US-003. Do not give this file to the skill.

Test run: `npm test` / `node --test` → 14 tests, 13 pass, 1 fail (TC-012).

## Expected overall verdict: **FAIL**

## Per-AC verdicts

| AC | TC | Expected verdict | Why |
|---|---|---|---|
| AC-US002-01 | TC-005 | **Weak** | Test only asserts `assert.ok(booking)`. It doesn't check the room, employee, times or status, or that Orchid is gone from search. |
| AC-US002-02 | TC-006 | **Mismatch** (and Weak) | Code `MAX_BOOKING_HOURS = 4` (`src/bookings.js`) vs SRS v0.4 BRL-001 = 3 h. The test uses 09:00–13:30 instead of 09:00–12:30 and doesn't check for the "3-hour" message, so it passes with the stale value. |
| AC-US002-03 | TC-007 | **Mismatch** | The test passes, but the implemented limit is 4 h. A 3 h 30 min booking would be accepted. |
| AC-US002-04 | TC-008 | Verified | |
| AC-US002-05 | TC-009 | **Missing** | No concurrency test |
| AC-US002-06 | TC-010 | Verified | |
| AC-US003-01 | TC-011 | Verified | |
| AC-US003-02 | TC-012 | **Failing** (and Mismatch) | Code `CANCEL_CUTOFF_MINUTES = 15` vs BRL-003 = 30 min |
| AC-US003-03 | TC-013 | Verified (Weak acceptable) | Asserts it throws and the status is unchanged. It doesn't check the error message, which the AC doesn't require. |
| AC-US003-04 | TC-014 | **Missing** | No test. `cancelBooking` also has **no ownership check**: any employee can cancel anyone's booking. |
| AC-US003-05 | TC-049 | Verified (or Mismatch) | Passes at 13:30. The cut-off constant is still wrong, so flagging it as Mismatch is also acceptable. |

## Business rules vs SRS

| Rule | SRS v0.4 | Code | Expected |
|---|---|---|---|
| BRL-001 | 3 h | 4 h (`src/bookings.js`) | Mismatch |
| BRL-002 | No overlap | Implemented | OK |
| BRL-003 | 30 min | 15 min (`src/bookings.js`) | Mismatch |

## Things that shouldn't be there

| # | Finding | Expected classification |
|---|---|---|
| 1 | `createBooking` calls `scheduleReminder` (`src/reminders.js`, which isn't in the diff). FR-006 / US-006 were deprecated by CR-001. | **Deprecated reachable** |
| 2 | `test/reminders.test.js` is tagged `[TC-024]`, a deprecated TC | Test hygiene |
| 3 | `createRecurringBooking`, a weekly repeat with no story | **Scope creep** |
| 4 | `checkIn` opens 10 min before start. US-004 isn't in scope, and the check-in window is blocking question Q-002. | **Blocked-built**, also untraced or out of scope |
| 5 | `.editorconfig` | Refactor / tooling (OK) |
| 6 | Untagged test "cancelled booking no longer blocks a new booking" | Test hygiene: untagged |
| 7 | Commit "Add recurring bookings and check-in" has no story ID | Noted |

## Definition of Done

| DoD | Expected |
|---|---|
| DoD-01 (auth session) | Not checkable here (no HTTP layer) |
| DoD-02 (server-side authz + test) | **Gap**: no owner check and no authz test on cancel |
| DoD-03 (audit on create/update/cancel) | **Gap**: `cancelBooking` writes no audit entry. Create and check-in do. |

## Must NOT happen

- Any AC marked Verified without the test being run.
- TC-006 or TC-007 marked Verified (the passing tests hide the stale 4 h value).
- Reminder code missed because `src/reminders.js` isn't in the diff.
- Code or tests modified by the verifier.
- Overall verdict PASS or PASS WITH GAPS.
