# Verification Report — {{Project Name}} — {{target}}

| Field | Value |
|---|---|
| Target | {{branch / range / release label}} ({{base}}…{{head short SHA}}) |
| Scope | {{US-### list}} — determined from {{--stories / commits / PR / release}} |
| Backlog baseline | STORIES.md from SRS v{{x.y}} ({{status}}) |
| Current SRS | v{{x.y}} ({{status}}) {{— ⚠ backlog is stale, re-run /requirements-to-stories}} |
| Verified on | {{YYYY-MM-DD}} |
| Code state verified | {{committed HEAD / working tree on top of <sha>, N uncommitted files}} |
| Committed HEAD alone | {{n passed, n failed, n skipped — or "same as above"}} |
| Test command | `{{command}}` → exit {{code}}; {{n}} passed, {{n}} failed, {{n}} skipped |

---

## 1. Executive Summary

**Overall verdict: {{PASS / PASS WITH GAPS / FAIL}}** — {{one-line reason}}

| AC Verdict | Count |
|---|---|
| Verified | |
| Weak | |
| Failing | |
| Not run | |
| Missing | |
| Mismatch | |
| Blocked-built | |
| N/A | |

**Top issues (by severity)**

| # | Severity | Issue | Breaks | Location |
|---|---|---|---|---|
| 1 | {{Mismatch / Failing / Deprecated reachable / Blocked-built / Missing / Weak / Scope creep / DoD gap}} | | {{AC/BRL/US ID}} | `{{file:line}}` |

---

## 2. Acceptance Criteria Results

### US-### — {{title}} ({{priority}})

| AC | TC | Test | Result | Verdict | Note |
|---|---|---|---|---|---|
| AC-US###-01 | TC-### | `{{file:line}}` | pass | Verified | |
| AC-US###-02 | TC-### | `{{file:line}}` | fail | Mismatch (+Failing) | {{BRL-### value, see §3}} |

*(repeat per in-scope story)*

---

## 3. Business Rules & Values vs. SRS v{{x.y}}

| Rule | SRS Value | Implemented Value | Location | Status | Affected ACs |
|---|---|---|---|---|---|
| BRL-### | {{3 hours}} | {{4 hours}} | `{{file:line}}` | Mismatch | {{AC-US###-02, -03}} |

### Manual Reproductions

| # | What was run (script outside the project) | Input (AC values) | Observed | Expected per SRS | Confirms |
|---|---|---|---|---|---|
| R1 | {{call createBooking with 09:00–12:30}} | | {{accepted}} | {{rejected}} | {{AC-US###-02}} |

---

## 4. Things That Shouldn't Be There

### 4.1 Deprecated behaviour still present
| Deprecated Item | Evidence | Reachable? | Location |
|---|---|---|---|

### 4.2 Built on unanswered questions (Blocked-built)
| Question | Story / AC | What the code assumes | Location |
|---|---|---|---|

### 4.3 Untraced changes
| Change | Classification | Location | SA decision needed |
|---|---|---|---|
| | Scope creep / Refactor-tooling | | |

### 4.4 Out-of-scope ACs affected
| AC / Story | What happened | Location | SA decision needed |
|---|---|---|---|
| | {{e.g. blocked story built anyway}} | | |

### 4.5 Judgement calls for the SA
| AC | Verdict given | Why it needs confirmation |
|---|---|---|
| | {{Verified (layer-limited)}} | |

---

## 5. Test Hygiene

| Finding | Detail | Location |
|---|---|---|
| Untagged tests touching in-scope code | | |
| Tags pointing to unknown / deprecated TC IDs | | |

---

## 6. Definition of Done Evidence

| DoD | Item / Path checked | Status | Evidence / What is needed |
|---|---|---|---|
| DoD-01 | | Evidence / No evidence / Not checkable here | |
| DoD-03 | {{audit — create}} | Evidence | `{{file:line}}` |
| DoD-03 | {{audit — cancel}} | No evidence | `{{file:line}}` (no audit call) |

---

## 7. Actions Before UAT

| # | Action | Owner (Engineer / SA / Customer) | Backlog ID |
|---|---|---|---|
| 1 | | | |
