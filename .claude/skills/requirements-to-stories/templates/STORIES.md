> {{If SRS not Approved, this is line 1:}} **DRAFT — based on unapproved requirements v{{x.y}}**

# Product Backlog — {{Project Name}}

| Field | Value |
|---|---|
| Generated from | `docs/REQUIREMENTS.md` v{{x.y}} ({{Status}}) |
| Generated on | {{YYYY-MM-DD}} |
| Reviewed by (SA) | {{name}} — *pending until signed* |

---

## Re-run Changes (only on re-runs; newest first)

| SRS Change (version, CR-ID) | Effect on Backlog |
|---|---|
| {{v0.4, CR-001: BRL-001 4 h → 3 h}} | {{AC-US002-02/03, TC-006/007 updated in place}} |
| {{v0.4, CR-001: FR-006 removed}} | {{US-006, AC-US006-01/02, TC-024/025, EP-03 deprecated; Q-007 closed}} |

---

## Structural Findings

| # | Finding | Affected IDs | Raised as |
|---|---|---|---|
| SF-01 | {{e.g. Gap in numbering: NFR-SEC-003 missing}} | | Q-### |

---

## Definition of Done (applies to every story)

> Example rows below. Keep only rows whose source ID exists in this SRS.

| # | Item | Source |
|---|---|---|
| DoD-01 | All ACs pass as automated or recorded manual tests | SRS §10 Release Acceptance Criteria |
| DoD-02 | Code reviewed and merged via PR; CI green (lint, unit tests, SAST, dependency scan) | NFR-MNT-001 |
| DoD-03 | Create/update/delete actions write audit log entries | NFR-SEC-004 |
| DoD-04 | API/page p95 response < {{500 ms}} under baseline load | NFR-PERF-001 |
| DoD-05 | No secrets in code; config via secret manager | NFR-SEC-003 |
| DoD-06 | {{…}} | {{NFR-…}} |

---

## NFR Handling

| NFR ID | Priority | Handling | Covered In |
|---|---|---|---|
| {{NFR-PERF-001}} | M | Specific AC | {{US-001 (AC-US001-05)}} |
| {{NFR-SEC-004}} | M | Cross-cutting (DoD) + enabler | {{DoD-03, US-011}} |
| {{NFR-USA-001}} | S | Uncovered — Q-### | — |

---

## Epic Overview

| Epic | Capability | Stories | Must | Should | Could |
|---|---|---|---|---|---|
| EP-00 | Platform & Non-Functional Enablers | | | | |
| EP-01 | {{…}} | | | | |

---

## EP-01 — {{Capability}}

### US-001 — {{Short title}}
**As a** {{ACT-### role}}, **I want** {{capability}}, **so that** {{benefit}} ({{BO-###}}).

| Traces | Priority | Size | Status |
|---|---|---|---|
| FR-###, BRL-### | M | M | Ready |

**Acceptance Criteria**

```gherkin
AC-US001-01 (happy path)
  Given {{precondition with concrete data}}
  When {{single action}}
  Then {{observable outcome}}

AC-US001-02 (validation — BRL-###)
  Given …
  When …
  Then …

AC-US001-03 (authorization — NFR-SEC-002)
  Given …
  When …
  Then …
```

**Test Cases**

| TC | AC | Type | Steps | Test Data | Expected Result | Auto | Status |
|---|---|---|---|---|---|---|---|
| TC-001 | AC-US001-01 | Functional | | | | Y | Ready |
| TC-002 | AC-US001-02 | Negative | | | | Y | Blocked (Q-###) |

**Notes / Assumptions:** {{⚠ Assumed … see Q-###}}

---

## EP-00 — Platform & Non-Functional Enablers

### US-0xx — {{e.g. Central audit logging}}
*(same structure as above; traces to NFR IDs)*

---

## Coverage Summary

| Source Type | Total | With Story | With Test Case | Uncovered |
|---|---|---|---|---|
| FR | | | | |
| BRL | | | | |
| NFR (Must) | | | | |
| INT | | | | |

**Uncovered IDs:** {{none / list with reason}}

**Open Questions:** {{n}} blocking, {{n}} non-blocking — see `OPEN-QUESTIONS.md`

---

## Deprecated Items

| ID | Reason | Change Request | Date |
|---|---|---|---|
| | | | |
