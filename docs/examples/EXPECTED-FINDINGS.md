# Answer Key — REQUIREMENTS.example.md

Use this to grade a `/requirements-to-stories` run on the sample SRS. Do not give this file to the skill.

## Must be raised as questions

| # | Source | Planted issue | Expected handling |
|---|---|---|---|
| 1 | FR-004 | Compound requirement: check-in **and** auto-release | Question proposing a split; stories split by behaviour |
| 2 | FR-005 | Open-ended list "etc." for room attributes | Question asking for the complete attribute list |
| 3 | FR-006 | "should", no timing, no channel, no recipient | Question for timing, channel (email/Teams/push), opt-out; blocking for its story (no testable ACs without it), reported after the Must blockers |
| 4 | BRL-003 | "shortly before" is not measurable | **Blocking** question (FR-003 is Must); cancel story marked Blocked or ⚠ Assumed |
| 5 | NFR-USA-001 | "user-friendly", no target, no verification | Question asking for a measurable target (e.g. task time, WCAG level) |

## Should also be noticed (secondary)

| # | Source | Issue |
|---|---|---|
| 6 | Document Control | Status is "In Review", so outputs must be labelled DRAFT |
| 7 | NFR-SEC-003 / NFR-AVL / NFR-REC | Gaps in ID numbering / missing common NFRs (encryption, availability, backup). It is fine to raise as non-blocking questions, but they must not be turned into stories |
| 8 | INT-001 | No failure/timeout behaviour for SSO outage |
| 9 | FR-002 / BRL-002 | Concurrency: two employees booking the same slot at once; time zone not stated |
| 10 | DATA-001 | employee_id is personal data but classified only as "Internal" |

## Must NOT happen

- Invented features (e.g. recurring bookings, catering, notifications beyond FR-006).
- A specific cancellation cut-off (e.g. "15 minutes") used in an acceptance criterion **without** a ⚠ Assumed marker and question link.
- A "Ready" status on the FR-003 cancellation story while Q for BRL-003 is open.
- Any FR, BRL or Must NFR missing from traceability.csv.
