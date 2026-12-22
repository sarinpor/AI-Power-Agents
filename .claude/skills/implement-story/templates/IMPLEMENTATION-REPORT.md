> {{If SRS not Approved, line 1:}} **DRAFT — based on unapproved requirements v{{x.y}}**

# Implementation Report — {{stories / report}} — {{YYYY-MM-DD}}

| Field | Value |
|---|---|
| Scope | {{US-### list, or verification report file}} |
| Backlog baseline | SRS v{{x.y}} ({{status}}); current SRS v{{x.y}} |
| Branch | {{name}} (base {{commit}}) — nothing committed or pushed |
| Test command | `{{command}}` |
| Baseline → now | {{n pass / n fail / n skip}} → {{n pass / n fail / n skip}} |

## 1. Summary

{{What is now true, in 3–5 lines. What was not done and why.}}

## 2. Work Table

| Story | AC | TC | Test (`file:line`) | Code (`file:line`) | Rule / ADR / DoD / Threat | Result |
|---|---|---|---|---|---|---|
| US-### | AC-US###-01 | TC-### | | | BRL-### | pass |

## 3. Red / Green Evidence

| TC | Before (failing for which reason) | After |
|---|---|---|
| | {{e.g. expected rejection, got a booking}} | pass |

## 4. Changes to Existing Tests

| Test | Change | Reason (contradiction with AC/SRS, or too weak) |
|---|---|---|
| | | |

## 5. Business Parameters

| Setting | Value | Source (rule, SRS version) | Location |
|---|---|---|---|
| | | | `file:line` |

## 6. Assumptions Built In

| Q-ID | Assumption | Where isolated | What changes if the answer differs |
|---|---|---|---|
| | | | |

## 7. Definition of Done

| DoD | Status (Implemented + tested here / Deferred / N/A) | Evidence or owner |
|---|---|---|
| | | |

## 8. Found but Not Changed

| # | Finding | Location | Why Not Changed | Decision Needed From |
|---|---|---|---|---|
| 1 | | `file:line` | {{scope creep / blocked-built / outside scope / needs SA}} | SA |

## 9. Not Implemented

| Story / AC | Reason | Unblocked By |
|---|---|---|
| | {{Blocked by Q-### / Deprecated}} | |

## 10. New Questions

| NQ-# (provisional) | Question | Blocking? |
|---|---|---|
| | | |

## 11. Commands Run

| Command | Result |
|---|---|
| | |

## 12. Proposed Commit Message

```
US-###: <summary> (BRL-###, …)
```
