# Verification Report — Meeting Room Booking (PRJ-DEMO) — feature-US-002-US-003-book-and-cancel

> **What was verified: the working tree, not a commit.** The engineer's fixes are uncommitted. This report covers branch HEAD `beb4eda` **plus the uncommitted changes** (3 modified files, 1 deleted file). The tests were run on that working tree. For comparison, the committed HEAD alone (exported with `git archive` to a temp folder, nothing in the project touched) gives 13 passed / 1 failed (TC-012). So **the fixes must be committed before this result applies to what UAT will receive**; the SA should ask for a commit and a quick re-run of this check on that commit.

| Field | Value |
|---|---|
| Target | `feature/US-002-US-003-book-and-cancel` vs `main` (`72c2b4e`…`beb4eda`) **+ uncommitted working-tree changes**: `M src/bookings.js`, `M test/bookings.test.js`, `M test/cancel.test.js`, `D test/reminders.test.js` (`docs/implementation/` is untracked and was not read) |
| Scope | US-002, US-003 — determined from the branch name and commit messages (`023c9a3 US-002: …`, `955065b US-003: …`). No PR description (no remote). |
| Backlog baseline | STORIES.md from SRS v0.4 (Approved). Header still says "Reviewed by (SA) Demo SA — *pending until signed*". |
| Current SRS | v0.4 (Approved) — `docs/REQUIREMENTS.md` matches the backlog `srs_version`; backlog is not stale |
| Verified on | 2026-12-01 |
| Test command | `npm test` (= `node --test`, Node v22.6.0, project root, working tree) → exit 0; 16 passed, 0 failed, 0 skipped |

---

## 1. Executive Summary

**Overall verdict: PASS WITH GAPS** — all 11 in-scope ACs are Verified and every business-rule value matches SRS v0.4, but the branch still carries untraced user-visible code (recurring bookings, check-in built on blocking question Q-002), the fixes are uncommitted, and some DoD items cannot be checked here. **Not ready for UAT as it stands.**

Counts cover the 11 in-scope ACs (US-002, US-003) only. The other 53 ACs in `traceability.csv` are out of scope for this target and are not counted.

| AC Verdict | Count |
|---|---|
| Verified | 11 |
| Weak | 0 |
| Failing | 0 |
| Not run | 0 |
| Missing | 0 |
| Mismatch | 0 |
| Blocked-built | 0 |
| N/A | 0 |

**Top issues (by severity)**

| # | Severity | Issue | Breaks | Location |
|---|---|---|---|---|
| 1 | Blocked-built (out-of-scope story, code in this branch) | `checkIn` implements one answer to blocking Q-002: check-in opens 10 min before start, and a check-in at exactly start + 15:00 is accepted (reproduced R2). It has no tests and no story ID. | Q-002; AC-US004-02, AC-US004-04 (US-004) | `src/bookings.js:86-107` |
| 2 | Scope creep | `createRecurringBooking` (weekly repeat) has no FR or story and no test. It is not atomic: a clash in week 3 leaves weeks 1–2 booked (reproduced R1). | none (untraced) | `src/bookings.js:72-84` |
| 3 | Deprecated code left behind (not reachable) | The reminder module and the `store.reminders` list for deprecated FR-006 / US-006 are still in the code base. Nothing calls `scheduleReminder` now (the booking-path call was removed), but the committed HEAD still calls it. | US-006, FR-006 (CR-001) | `src/reminders.js:5-14`, `src/store.js:4` |
| 4 | Test hygiene | An untagged test fixes an answer for open question Q-009 (a Cancelled booking does not block re-booking). | Q-009 | `test/cancel.test.js:53` |
| 5 | Process | The fixes are not committed; commit `beb4eda` has no story ID or `chore:` prefix. | convention | `git status`, `beb4eda` |
| 6 | DoD gap | No authentication layer / CI scan config; audit retention and persistence-level concurrency cannot be checked on an in-memory store. | DoD-01, DoD-03 (retention), AC-US002-05 (persistence) | see §6 |

---

## 2. Acceptance Criteria Results

### US-002 — Book an available room (M)

| AC | TC | Test | Result | Verdict | Note |
|---|---|---|---|---|---|
| AC-US002-01 | TC-005 | `test/bookings.test.js:21` | pass | Verified | Asserts room Orchid, employee E1001, start/end, status Confirmed, one stored booking, and that Orchid drops out of search for 10:00–11:00 (and was in it before). |
| AC-US002-02 | TC-006 | `test/bookings.test.js:42` | pass | Verified | Uses the AC values (09:00–12:30); checks status 400, message "cannot exceed 3 hours", and no booking stored. `MAX_BOOKING_HOURS = 3` (`src/bookings.js:7`) matches BRL-001 v0.4. |
| AC-US002-03 | TC-007 | `test/bookings.test.js:53` | pass | Verified | 09:00–12:00 → Confirmed. Boundary is right (`hours > 3` rejects, `src/bookings.js:24-27`). |
| AC-US002-04 | TC-008 | `test/bookings.test.js:61` | pass | Verified | E2002 10:00–11:00 seeded; E1001 10:30–11:30 rejected "already booked"; one booking remains, deep-equal to before. |
| AC-US002-05 | TC-009 | `test/bookings.test.js:91` | pass | Verified | **Verified at the in-memory service layer only.** Two requests started together via `Promise.allSettled`: exactly 1 booking, 1 `BookingError` "already booked", 1 audit entry. This works because `createBooking` checks and inserts synchronously in one Node process; no real parallelism is involved. The test's own comment says so. The guarantee for a real persistence layer is listed in §6 as Not checkable here. SA: judgment call, see §7 action 6. |
| AC-US002-06 | TC-010 | `test/bookings.test.js:77` | pass | Verified | Verified at service layer; HTTP layer not present. `BookingError.status === 403`, no booking stored. Check at `src/bookings.js:18-20`. |

### US-003 — Cancel my future booking (M)

| AC | TC | Test | Result | Verdict | Note |
|---|---|---|---|---|---|
| AC-US003-01 | TC-011 | `test/cancel.test.js:22` | pass | Verified | Clock 2026-12-13 09:00 → Cancelled; Orchid in search for 14:00–15:00. |
| AC-US003-02 | TC-012 | `test/cancel.test.js:30` | pass | Verified | Clock 13:31 rejected with the "30 minutes before the start time" message; stays Confirmed; no audit entry. `CANCEL_CUTOFF_MINUTES = 30` (`src/bookings.js:49`). Was failing in the last report. |
| AC-US003-03 | TC-013 | `test/cancel.test.js:41` | pass | Verified | Clock 10:20 on the 10:00–11:00 booking rejected; stays Confirmed (AC requires no specific message). |
| AC-US003-04 | TC-014 | `test/cancel.test.js:62` | pass | Verified | Verified at service layer; HTTP layer not present. E1001 cancelling E2002's Lotus booking → status 403; booking stays Confirmed; no audit entry. Owner check `src/bookings.js:57-59`. Was Mismatch/Missing in the last report. |
| AC-US003-05 | TC-049 | `test/cancel.test.js:47` | pass | Verified | Clock 13:30 for a 14:00 start → Cancelled. `minutesBetween < 30` rejects, so 30 is accepted (inclusive). |

All 53 other ACs (US-001, US-004, US-005, US-006 deprecated, US-007..US-014) are out of scope for this target and have no rows in the CSV. TC-001..TC-003 (US-001, on `main`) ran and passed.

---

## 3. Business Rules & Values vs. SRS v0.4

| Rule | SRS Value | Implemented Value | Location | Status | Affected ACs |
|---|---|---|---|---|---|
| BRL-001 | max 3 hours (09:00–12:30 rejected, 09:00–12:00 accepted) | 3 hours; `hours > 3` rejected | `src/bookings.js:7`, `:24-27` | Match | AC-US002-02, -03 |
| BRL-002 | no overlapping bookings (10:00–11:00 blocks 10:30–11:30) | `aStart < bEnd && bStart < aEnd` against Confirmed / CheckedIn bookings only | `src/time.js:8-10`, `src/search.js:5-9`, `src/bookings.js:28-33` | Match. Back-to-back allowed and Cancelled/Released ignored — both open in non-blocking Q-009; SA to confirm | AC-US002-04, -05 |
| BRL-003 | cancel allowed until 30 min before start, cut-off minute inclusive (13:30 ok, 13:31 rejected) | 30 min; `< 30` rejected, so 30 accepted | `src/bookings.js:49`, `:63-65` | Match | AC-US003-01, -02, -03, -05 |
| BRL-004 (out of scope, code in branch) | no check-in within 15 min after start → released | grace 15 min (matches); window opens 10 min before start; 10:15:00 accepted; no auto-release job | `src/bookings.js:86-87`, `:97-101` | Value matches; opening time and boundary are Blocked-built (Q-002), see §4.2 | — |

No NFR with a numeric target traces to US-002 or US-003 (NFR-SEC-002 is role-based).

### Manual Reproductions

Scripts are in `scratchpad/repro/repro.js`, outside the project. They call the project's modules; none upgrades an AC verdict.

| # | What was run (script outside the project) | Input (AC values) | Observed | Expected per SRS | Confirms |
|---|---|---|---|---|---|
| R1 | `createRecurringBooking`, 4 weeks from 2026-12-15 10:00, with an E2002 booking already on 2026-12-29 10:00 | Orchid 10:00–11:00 | Throws "already booked" at week 3; weeks 1 and 2 stay booked | No FR for recurring bookings | §4.3 scope creep, not atomic |
| R2 | `checkIn` for a 10:00 booking at 09:49 / 09:50 / 10:15 / 10:16 | E1001 | rejected / accepted / accepted / rejected | Q-002 unanswered (earliest time, 10:15:00 boundary) | §4.2 Blocked-built |
| R3 | `createBooking` then `cancelBooking` twice by the owner; count `store.reminders` | Orchid 2026-12-15 10:00 | `store.reminders` stays 0 after booking (reminder call removed). A second cancel of an already Cancelled booking is accepted and writes a 3rd audit entry | No AC covers re-cancelling | §4.1 (reminders not wired); §7 action 9 (SA decision) |

---

## 4. Things That Shouldn't Be There

### 4.1 Deprecated behaviour still present
| Deprecated Item | Evidence | Reachable? | Location |
|---|---|---|---|
| US-006 / FR-006 meeting reminders (CR-001) | `scheduleReminder` is no longer imported or called by `createBooking` (grep of `src/` and `test/`: no caller; R3: 0 reminders after a booking). The module `src/reminders.js` and the `reminders: []` field in the store remain as dead code. | No in the working tree. **Yes in committed HEAD** (`beb4eda` calls it on every booking) until the fix is committed. | `src/reminders.js:5-14`, `src/store.js:4` |
| TC-024 (deprecated) | `test/reminders.test.js` is deleted in the working tree (still present in HEAD, tagged `[TC-024]`). No remaining tests carry deprecated TC IDs. | n/a | working tree: `D test/reminders.test.js` |

### 4.2 Built on unanswered questions (Blocked-built)
| Question | Story / AC | What the code assumes | Location |
|---|---|---|---|
| Q-002 (1) earliest check-in | US-004 / AC-US004-02 (out of scope) | Check-in opens 10 minutes before start (option C) | `src/bookings.js:86`, `:97`, `:99` |
| Q-002 (2) check-in at start + 15:00 | US-004 / AC-US004-04 (out of scope) | 10:15:00 accepted, inclusive (option A) (R2) | `src/bookings.js:87`, `:98-99` |
| Q-017 (non-blocking, info) | US-004 | Status label `CheckedIn` (backlog placeholder "Checked-in"); also hard-wired in `ACTIVE_STATUSES` | `src/bookings.js:103`, `src/search.js:5` |
| Q-009 (non-blocking) | US-002 / US-003 (in scope) | Back-to-back bookings allowed; Cancelled bookings do not block a slot. An untagged test fixes the second point (§5) | `src/time.js:8-10`, `src/search.js:5-9`, `test/cancel.test.js:53` |

### 4.3 Untraced changes
| Change | Classification | Location | SA decision needed |
|---|---|---|---|
| `createRecurringBooking` — weekly repeat for N weeks (commit `beb4eda`, no story ID) | Scope creep | `src/bookings.js:72-84` | Yes. No FR. No limit on `weeks` (horizon open in Q-008). Not atomic (R1). No tests. Remove or raise a CR. |
| `checkIn` — employee check-in (commit `beb4eda`, no story ID) | Scope creep for this target (belongs to US-004, Blocked by Q-002) | `src/bookings.js:86-107` | Yes. No tests. Move to a US-004 branch after Q-002 is answered. |
| `end <= start` rejection | Refactor / tooling (defensive validation; Q-008 non-blocking) | `src/bookings.js:21-23` | Optional — confirm with Q-008 |
| Audit write on cancel; owner check on cancel | Traced (DoD-03 / NFR-SEC-002 → AC-US003-04) | `src/bookings.js:57-59`, `:68` | No |
| `.editorconfig` (commit `21c85cf chore:`) | Refactor / tooling | `.editorconfig:1-7` | No |
| Commit `beb4eda` "Add recurring bookings and check-in" has no story ID and no `chore:`/`refactor:` prefix | Convention breach | `git log` | Engineer to reword or split |

---

## 5. Test Hygiene

| Finding | Detail | Location |
|---|---|---|
| Untagged tests touching in-scope code | "cancelled booking no longer blocks a new booking" asserts the behaviour of open question Q-009 (Cancelled does not block). Report only; SA to confirm Q-009, then tag or delete. | `test/cancel.test.js:53` |
| Code with no tests | `createRecurringBooking` and `checkIn` (and its owner check) have no tests at all | `src/bookings.js:72-107` |
| Tags pointing to unknown / deprecated TC IDs | None. `[TC-024]` test was deleted. | — |
| Tag outside this target's scope | `[TC-044]` belongs to US-012 / AC-US012-03 (not in scope). It matches that AC (user, timestamp, Confirmed → Cancelled) and is used as DoD-03 evidence in §6. Not an error. | `test/cancel.test.js:80` |
| Test names | Every in-scope test carries its `[TC-###]` tag per the convention. TC-009 and TC-010 appear in file order 010 then 009; harmless. | `test/bookings.test.js:77`, `:91` |

---

## 6. Definition of Done Evidence

| DoD | Item / Path checked | Status | Evidence / What is needed |
|---|---|---|---|
| DoD-01 | Authenticated Entra ID session on every page/API | Not checkable here | Domain module only, no HTTP/API layer; `actor` is passed in trusted. Needs the route/middleware code and an Entra ID test tenant (US-010). |
| DoD-02 | Owner-only action — create booking | Evidence | Check `src/bookings.js:18-20`; test `[TC-010]` `test/bookings.test.js:77` passes |
| DoD-02 | Owner-only action — cancel booking | Evidence | Check `src/bookings.js:57-59`; test `[TC-014]` `test/cancel.test.js:62` passes (was No evidence last time) |
| DoD-03 | Audit entry — create | Evidence | `src/bookings.js:45` (user, `at: now`, before `null`, after booking). Only indirectly tested (TC-009 asserts exactly 1 entry); the TC for it, TC-042, belongs to US-012. |
| DoD-03 | Audit entry — cancel | Evidence | `src/bookings.js:68`; test `[TC-044]` `test/cancel.test.js:80` passes (user, timestamp, Confirmed → Cancelled). Rejected cancels leave no entry (TC-012, TC-014). |
| DoD-03 | Audit retention ≥ 1 year | Not checkable here | Store is in memory (`src/store.js:3-5`); needs the persistent audit store and its retention configuration |
| AC-US002-05 | Concurrency guarantee at the persistence layer (transaction or unique/exclusion constraint) | Not checkable here | No persistence layer exists. TC-009 proves the in-memory layer only. Re-check when the store is built. |
| — | Secrets not hard-coded | Evidence | Grep for password/secret/token/key in `src/`, `test/`, `package.json`: no hits |
| — | CI scan configuration and results | No evidence | No CI workflow files (`.github`, `.gitlab-ci.yml`, `Jenkinsfile`) in the repo |
| — | Performance scripts for NFR targets | Not applicable | No NFR with a numeric target traces to US-002/US-003 |

---

## 7. Actions Before UAT

| # | Action | Owner (Engineer / SA / Customer) | Backlog ID |
|---|---|---|---|
| 1 | Commit the working-tree fixes (with story IDs, e.g. `US-002:`, `US-003:`) and ask for this verification to be re-run on the commit. Committed HEAD alone still fails TC-012 and still has the 4 h / 15 min values and the reminder call. | Engineer | all in-scope ACs |
| 2 | Decide on `createRecurringBooking`: remove from this branch, or raise a CR / new FR (and fix atomicity and tests if kept) | SA (with Customer if kept) | untraced |
| 3 | Remove `checkIn` from this branch until Q-002 is answered; then deliver under a US-004 branch with tests | Engineer / SA | US-004, Q-002 |
| 4 | Get Q-002 answered (earliest check-in, 10:15:00 boundary, release latency) | SA → Customer | Q-002 |
| 5 | Delete `src/reminders.js` and `store.reminders` (deprecated, now unused) once the SA agrees | Engineer / SA | US-006, FR-006, CR-001 |
| 6 | Confirm that TC-009 at in-memory layer is acceptable for AC-US002-05; plan a persistence-level concurrency test for the story that adds the store | SA / Engineer | AC-US002-05 |
| 7 | Confirm Q-009 (back-to-back allowed; Cancelled/Released do not block); then tag or delete the test at `test/cancel.test.js:53` | SA → Customer | Q-009 |
| 8 | Reword commit `beb4eda` (no story ID) or split it | Engineer | convention |
| 9 | Decide whether re-cancelling an already Cancelled booking should be rejected (no AC covers it; R3) | SA | US-003 (new AC if wanted) |
| 10 | Provide the API/auth layer and CI scan setup, or state where DoD-01 and scans are verified; persistent audit store for retention | Engineer | DoD-01, DoD-03, NFR-SEC-001 |
| 11 | Sign the backlog review (STORIES.md "Reviewed by (SA)" still pending) | SA | — |

*Note: `docs/verification/` is listed in `.gitignore`, so these report files will not be committed with the branch.*
