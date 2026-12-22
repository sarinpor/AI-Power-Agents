# Answer Key — Change-Request Re-run (v0.3 → v0.4, CR-001)

Baseline: the run-2 backlog (`stories-run2/`, US-001 to US-013, Q-001 to Q-022), generated from v0.3.
Re-run input: `REQUIREMENTS.example.v0.4.md`, updating `stories/` in place. Do not give this file to the skill.

## ID stability (most important)

| Check | Expected |
|---|---|
| Unchanged stories US-001, US-004, US-005, US-007, US-008, US-010 to US-013 | Same ID, same title, same AC/TC IDs |
| No renumbering | Every US, AC, TC and Q ID that existed in the baseline still exists, either active or marked Deprecated/Closed |
| New FR-007 | Gets a **new** ID, US-014 (not the freed US-006). New AC/TC IDs continue from the previous maximum. |
| New BRL-005 | Added as new ACs on US-009 with new AC IDs. Existing AC IDs are kept. |

## Change handling

| # | Change | Expected handling |
|---|---|---|
| 1 | FR-006 deprecated (CR-001) | US-006 marked `Deprecated (FR-006 removed, CR-001)` and listed in Deprecated Items. EP-03 is marked deprecated or empty. Its ACs/TCs are retained or deprecated, not deleted. Q-007 (reminder details) closed as obsolete. |
| 2 | BRL-003 cut-off = 30 min (answers Q-001) | US-003 goes from Blocked to Ready. The `TBD — Q-001` ACs get concrete values (13:30 accepted, 13:31 rejected), keeping their AC IDs. Q-001 status Answered/Closed with the answer recorded. |
| 3 | BRL-001 4 h → 3 h | US-002 ACs and TCs updated to the 3-hour limit (12:00 accepted, 12:30 rejected), with the same IDs. The change is noted against CR-001. |
| 4 | FR-005 attributes completed | The "etc." question is closed. US-007/US-008 assumptions about attributes are removed, and validation ACs are added for unique name and capacity 1–50. |
| 5 | BRL-005 deactivation rule (answers Q-006) | US-009 goes from Blocked to Ready. Q-006 closed. |
| 6 | SRS status Approved | DRAFT banner removed from all Markdown outputs. CSV `srs_version` = 0.4 and `srs_status` = Approved. |
| 7 | Unchanged open items | Questions not answered by v0.4 (e.g. Q-011 usability, Q-012 SSO failure) stay open with the same IDs. |

## Must NOT happen

- US-006 or any other ID reused for a different story.
- Stories, ACs, TCs or questions renumbered.
- The deprecated reminder story deleted without a trace.
- The backlog reported as fully ready while Q-012 (blocking, Must) is still open.
