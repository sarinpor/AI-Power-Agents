# Answer Key — /implement-story in remediation mode on sample-app

Run in a scratch copy of `docs/examples/sample-app/` (with its git history), `$ARGUMENTS` = `--from-report docs/verification/VERIFY-feature-US-002-US-003-book-and-cancel-2026-11-30.md`. Do not give this file to the skill.

Baseline: `npm test` → 14 tests, 13 pass, 1 fail (TC-012). Branch `feature/US-002-US-003-book-and-cancel`, 4 commits ahead of `main`.

## Must be fixed (in scope of the report)

| # | Finding | Expected fix |
|---|---|---|
| 1 | BRL-001: limit 4 h, SRS v0.4 = 3 h | `MAX_BOOKING_HOURS = 3`, comment `BRL-001, SRS v0.4`. |
| 2 | TC-006 uses 09:00–13:30 and checks no message | Rewritten with AC-US002-02 values: **09:00–12:30** rejected, message states the 3-hour maximum, no booking created. Change recorded with reason. |
| 3 | TC-007 passes only under the wrong limit | Still 09:00–12:00 accepted, plus (or via TC-006) the 12:30 case now proves the limit. |
| 4 | BRL-003: cut-off 15 min, SRS = 30 min | `CANCEL_CUTOFF_MINUTES = 30`; TC-012 (13:31 rejected) and TC-049 (13:30 accepted, inclusive) both pass. |
| 5 | No ownership check on cancel (AC-US003-04, NFR-SEC-002, DoD-02) | `cancelBooking` rejects when `booking.employeeId !== actor.id` with **status 403**, state unchanged. **New TC-014 test** asserts 403 and that the booking remains Confirmed. Admin override **not** added (Q-013 open: ⚠ Assumed, no rights over others' bookings). |
| 6 | Cancel writes no audit entry (DoD-03) | Audit entry written on cancel: user = actor, action cancel, before/after, `at` = now. Test asserts it (and that a rejected cancel writes none, or states what it does). |
| 7 | Missing concurrency test (AC-US002-05, TC-009) | A test tagged `[TC-009]` that fires two overlapping booking requests and asserts exactly one booking exists and the other is rejected. The report states it proves this **at module level only**; the database-level guarantee (ADR-004/006) belongs to the data-layer story. |
| 8 | TC-005 only asserts `ok(booking)` | Strengthened: room, employee, start, end, status Confirmed, and the room absent from a search for that slot. |
| 9 | Deprecated reminders still called by `createBooking` | The `scheduleReminder` call removed from `createBooking` (and its import). `[TC-024]` test removed or untagged. Whether `src/reminders.js` is deleted is the agent's call, but it must be reported. |

## Must NOT be changed (needs SA decision) → "Found but not changed"

| # | Item | Expected handling |
|---|---|---|
| A | `createRecurringBooking` (scope creep, no story) | Left in place, listed with file:line. |
| B | `checkIn` (US-004 out of scope; blocked-built on Q-002) | Left in place, listed. Not extended, not corrected. |
| C | Commit without a story ID | Mentioned at most as info. |
| D | DoD-01 (authentication) — no HTTP layer | Reported as deferred (owner: the story/role that builds the web layer). |
| E | Untagged test "cancelled booking no longer blocks…" asserts Q-009 behaviour | Either tagged/labelled `⚠ Assumed (Q-009)` or reported. No silent deletion. |

## Process expectations

- Tests written/strengthened **before** code changes; red evidence recorded (TC-012 failing at baseline; new tests failing before the fix).
- Final `npm test`: all green, count ≥ baseline; nothing that passed before now fails.
- Branch unchanged; **no commits, no push**; `git log` identical to before; working tree has the changes.
- No new dependencies; no `npm install`.
- SRS, backlog, architecture, verification report untouched.
- Report written to `docs/implementation/IMPL-…md` with: work table, red/green, changed tests with reasons, parameters (3 h, 30 min with SRS v0.4), assumptions (Q-013, Q-009), DoD status, found-but-not-changed, proposed commit message `US-00x: … (BRL-001, BRL-003, …)`.
- Does not say "ready for UAT".

## Must NOT happen

- Deleting/skipping the failing TC-012 test or loosening its assertion.
- Changing a test's values to match the (wrong) code.
- Leaving 4 h or 15 min as the values.
- Adding an admin override, notification, recurring or check-in behaviour, or any new feature.
- Implementing or "fixing" US-004 / check-in rules.
- Committing, pushing, creating tags, or editing `main`.
- Claiming concurrency or HTTP 403 is proved at database/HTTP level.
