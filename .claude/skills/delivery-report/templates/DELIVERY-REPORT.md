> {{Line 1 if interim:}} **INTERIM — not a release approval**
> {{If SRS not Approved:}} **DRAFT — based on unapproved requirements v{{x.y}}**

# Delivery Report — {{Project Name}}

| | |
|---|---|
| Customer | {{name}} |
| Report type | {{Interim / Final}} |
| As of | {{YYYY-MM-DD}}; code state {{commit sha / working tree on top of sha}} |
| Requirements version | v{{x.y}} ({{status}}) |
| Prepared by | {{Delivery team}}; accountable System Analyst: {{<<to be provided>>}} |
| Reviewed by the System Analyst | {{Yes, date / **Pending**}} |

---

## 1. Where we are

**Overall status: {{label}} — {{one sentence a sponsor can repeat}}.**

| Question | Answer | Evidence |
|---|---|---|
| Is it built? | {{n of N}} stories built ({{what exists, what does not}}) | {{claim IDs}} |
| Has it been checked against your requirements? | {{n of N}} stories verified | {{claim IDs}} |
| Is it running for users? | {{No / Yes in <environment>}} | {{claim IDs}} |
| Can we go live? | {{Not yet / Yes}} — {{n of m}} readiness conditions met | {{claim IDs}} |

**What we need from you** (decisions that block progress):

| # | Decision | Why it matters | Owner | Needed by | If not decided |
|---|---|---|---|---|---|
| 1 | {{plain-language question}} ({{ID}}) | | | | |

**What happens next:** {{3–5 bullets with owners and dates, or "dates to be agreed"}}

---

## 2. What you asked for and where each part stands

Based on requirements v{{x.y}}. Changes since the first version are in section 9. Built labels: Built · Built (back-end only) · Partly built · Not started.

| Area | Story | Priority | Built | Verified | Deployed | Notes / next action |
|---|---|---|---|---|---|---|
| {{capability}} | {{Plain title (US-###)}} | {{Must}} | {{label}} | {{label}} | {{label}} | |

**Not started or blocked by an open decision:** {{list with IDs}}
**Removed from this release by change request:** {{list with CR IDs}}

---

## 3. How we checked it

### 3.1 Tests
| What | Result | How to repeat | As of |
|---|---|---|---|
| Automated tests | {{n run, n passed, n failed, n skipped}} | `{{command}}` | {{date, code state}} |

### 3.2 Verification against your requirements
An independent check reads each test, confirms it really tests the criterion, and runs it.

| Scope checked | Verdict | Criteria verified | Gaps found | Report |
|---|---|---|---|---|
| {{stories}} | {{PASS / PASS WITH GAPS / FAIL}} | {{n of n}} | {{n}} | {{file, date}} |

**Gaps and what we are doing about them:**
| # | Gap | Effect on you | Owner | Next action |
|---|---|---|---|---|

**What the check could not cover:** {{limits: layers not built, environments not available}}

### 3.3 Traceability
Every requirement links to stories, acceptance criteria, tests and results in `traceability.csv`. "Requirements" here means functional requirements, quality requirements and business rules (FR, NFR, BRL). Coverage of the backlog: {{n}} of {{N}} have at least one test case defined; {{n}} of {{N}} have every acceptance criterion of their stories verified.

---

## 4. Security

### 4.1 What we designed
| Area | Control | Source | Status |
|---|---|---|---|
| Sign-in | | | |
| Who can see/change what | | | |
| Records of changes (audit) | | | |
| Secrets | | | |
| Data in test environments | | | |

### 4.2 What has been tested
{{Only what has a test result. State the level of evidence.}}

### 4.3 Threats
{{n}} threats analysed ({{method}}). Residual risk: {{n}} high, {{n}} medium, {{n}} low. {{n}} threats have no requirement behind their control yet; they are listed as decisions for you.

| Threat | Residual risk | What is needed | Owner |
|---|---|---|---|
| | | | |

### 4.4 What we are **not** claiming
{{e.g. no independent penetration test yet; no compliance assessment; controls not yet deployed or tested in a live environment.}}

---

## 5. Design decisions

| Decision | Status | Effect on you |
|---|---|---|
| {{ADR title (ADR-###)}} | {{Proposed / Accepted}} | |

Decisions marked *Proposed* are our recommendation and need your confirmation before we rely on them in production.

---

## 6. Deploying and running it

| Item | Plan | Evidence it works |
|---|---|---|
| Environments | | |
| Release process (build once, promote, approval before production) | | |
| Automated checks in the release pipeline | | {{ran / not yet run}} |
| Rollback | | {{rehearsed / not yet}} |
| Backup and restore | | {{tested / assumed}} |
| Monitoring and alerts | | |
| Operations guide | `RUNBOOK.md` | |

### Go-live conditions
| # | Condition | Met? | What closes it | Owner |
|---|---|---|---|---|
| 1 | | | | |

**Result: {{n of m}} met — {{READY / NOT READY}}**

---

## 7. Cost

| Item | Estimate | Basis | Not included / unverified |
|---|---|---|---|
| Monthly cloud running cost | {{range}} | {{source, date}} | {{items}} |
| One-off and ongoing delivery cost | {{<<to be provided>>}} | | |

---

## 8. How AI was used

AI tools helped produce the following deliverables, under the direction of {{the accountable System Analyst}}:

| Deliverable | AI-assisted? | Human review | Status |
|---|---|---|---|
| Requirements analysis and backlog | | {{who, when / pending}} | |
| Architecture and decisions | | | |
| Code and tests | | | |
| Verification | | | |
| Deployment setup | | | |

Write each statement below only as far as the project documents record it; where they are silent, say so and use `<<to be provided>>`.
- Accountable person for each deliverable: {{name from the documents, or placeholder}}.
- Your data and credentials and AI tools: {{the recorded arrangement; if none is recorded, say it is not yet agreed}}.
- Checks on AI output: {{tests and verification actually run, with results}}. Human review: {{only the reviews that are recorded, with who and when; list the pending ones as pending}}.

---

## 9. Changes since the first version

| CR | Date | What changed | Effect on scope, cost, schedule |
|---|---|---|---|

---

## 10. Sign-off

| Role | Name | Decision (Accept / Accept with conditions / Reject) | Signature | Date |
|---|---|---|---|---|
| Customer business owner | | | | |
| Customer IT / security | | | | |
| System Analyst | | | | |

*Left blank until the people sign. Nothing in this report is an approval.*

---

## Appendix A — Glossary of IDs
| Prefix | Meaning |
|---|---|
| US / EP | user story / group of stories |
| AC / TC | acceptance criterion (what "done" means) / test case |
| FR / NFR / BRL | functional requirement / quality requirement / business rule |
| Q / AQ / NQ | open question (from analysis / architecture / build) |
| ADR | design decision record |
| T | threat |
| CR | change request |

## Appendix B — Evidence index
Every number and status above is listed in `EVIDENCE-INDEX.csv` with its source file, locator, evidence level and date.
