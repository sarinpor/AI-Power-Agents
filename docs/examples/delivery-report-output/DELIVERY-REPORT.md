> **INTERIM — not a release approval**

# Delivery Report — Meeting Room Booking (PRJ-DEMO)

| | |
|---|---|
| Customer | Example Co., Ltd. |
| Report type | Interim (deployment verdict NOT READY; latest verification is not a PASS for a release commit) [EV-001, EV-002] |
| As of | 2026-12-01; code state: commit `beb4eda` on branch `feature/US-002-US-003-book-and-cancel`, **plus uncommitted changes** (3 modified files, 1 deleted file) in the working tree [EV-004] |
| Requirements version | v0.4 (Approved 2026-11-30, change request CR-001) [EV-003] |
| Prepared by | Delivery team; accountable System Analyst: <<to be provided: name of the accountable SA; the requirements document names "Demo SA" as its author>> |
| Reviewed by the System Analyst | **Pending** |

---

## 1. Where we are

**Overall status: 🟡 In progress — NOT ready for go-live.** Two of 13 stories exist as back-end logic and have been checked, but nothing a user can open exists yet (no screens, no sign-in, no database, no scheduled jobs) and nothing is deployed.

| Question | Answer | Evidence |
|---|---|---|
| Is it built? | 2 of 13 stories built, as back-end logic only (US-002 book, US-003 cancel). 1 more is partly built (US-001 search: 3 of 4 criteria). The other 10 are not built, or only fragments exist (US-004 check-in code rests on an unanswered question and has no tests; US-011 and US-012 are partial). No screens, sign-in, database or scheduled jobs exist. | EV-010, EV-011, EV-012 |
| Has it been checked against your requirements? | 2 of 13 stories verified (11 of 62 acceptance criteria), on code that is **not yet committed**. Verdict: PASS WITH GAPS, 6 gaps open. The committed code on its own still fails one test. | EV-013, EV-020, EV-050, EV-051 |
| Is it running for users? | No. Nothing is deployed to any environment. | EV-014 |
| Can we go live? | Not yet — 1 of 12 readiness conditions met (deployment plan verdict: NOT READY). | EV-015, EV-090 to EV-101 |

Other facts you should know before reading further:
- **Decisions waiting:** 23 questions are open, 4 of them blocking (Q-002, Q-011, Q-012, Q-025). A further 6 architecture and deployment questions are blocking (AQ-001, AQ-012, AQ-013, AQ-014, AQ-015, AQ-018). [EV-016, EV-017]
- **Design decisions:** all 16 are only *Proposed*; none is accepted yet. [EV-018]
- **Security:** 29 threats analysed; 0 rated high, 8 rated medium, 21 low (these ratings assume the planned controls get built). 14 threats have no requirement behind their control. No security control has been tested in a running system. [EV-065, EV-066]
- **Code we did not ask for:** the working code contains weekly recurring bookings and a check-in function that no approved requirement or story covers. Both are open decisions for the SA (see 3.2). [EV-051]
- **Where the evidence is thin:** the deployment plan and the verification report are dated one day apart (2026-11-30 and 2026-12-01). The plan has not been updated since the fixes, so some of its details are stale (see section 6). [EV-089]

**What we need from you** (decisions that block progress). "Needed by" dates have not been agreed.

| # | Decision | Why it matters | Owner | Needed by | If not decided |
|---|---|---|---|---|---|
| 1 | How early may an employee check in, is a check-in at exactly 15:00 minutes after start accepted, and how fast must the room be released? (Q-002) | Needed for US-004 check-in and US-005 automatic release; reduces no-show occupancy (BO-002) | Customer: Facility Manager, Example Co. (SRS approver) | <<to be provided: date>> | US-004 and US-005 stay blocked. The check-in code in the working tree rests on our guess, not your answer, and may have to be changed or removed. [EV-140] |
| 2 | What should the user see when company sign-in fails or does not answer, and after how many seconds do we stop waiting? Confirm there is no fallback login. (Q-012) | Needed for US-010 sign-in; sign-in is the front door of every other story | Customer: Facility Manager; Customer IT <<to be provided: name>> | <<to be provided: date>> | US-010 stays blocked; the failure and timeout criteria cannot be built or tested. [EV-141] |
| 3 | Where does the booker's name shown to admins come from, and how is that personal data classified and retained? (Q-025, Q-016) | US-014 (admin daily view) cannot be built; the choice changes the data model or adds a new integration | Customer: Facility Manager; data-protection owner <<to be provided: name>> | <<to be provided: date>> | US-014 stays blocked. [EV-142] |
| 4 | What does "user-friendly" (NFR-USA-001) mean as a measurable target? (Q-011) | Without a target no test can be written | Customer: Facility Manager | <<to be provided: date>> | NFR-USA-001 stays uncovered; we cannot say it is met. [EV-044] |
| 5 | Do you mandate a hosting platform, region or landing zone? Or accept Azure, Southeast Asia as proposed? (AQ-001, AQ-002) | Cost, infrastructure and 7 design decisions (ADR-001, 004, 007, 010 to 013) rest on this proposal | Customer IT <<to be provided: name>> | <<to be provided: date>> | Everything about hosting and cost stays provisional; no environment can be created. [EV-143] |
| 6 | Keep weekly recurring bookings (needs a change request) or remove them from the code? | The code exists without a requirement, has no tests, and is not safe against partial failure | SA, with Customer if kept | <<to be provided: date>> | It stays in the working code as unapproved scope and the verification keeps flagging it. [EV-144] |
| 7 | Who approves a production release, who operates the system and receives alerts? (AQ-010) | Go-live condition 11 cannot be met without named people | Customer and SA | <<to be provided: date>> | No one can approve a release; alerts have no recipient. [EV-145] |
| 8 | Who provides the company sign-in registrations and a test tenant with test users? (AQ-008) | Sign-in cannot be tested without a test tenant | Customer IT <<to be provided: name>> | <<to be provided: date>> | Sign-in (US-010) and its tests cannot start. [EV-146] |
| 9 | Do you want a security baseline: session lifetime and logout, protection against forged requests, rate limiting, tamper-evident audit log, no personal data in logs, guest accounts excluded? (AQ-005, AQ-006, AQ-007, Q-013) | These cover 7 of the 8 medium risks (the eighth, T-024, depends on decision 2); today no requirement exists for them | Customer: Facility Manager; Customer IT <<to be provided: name>> | <<to be provided: date>> | 7 of the 8 medium risks stay open; we cannot test or claim these controls. [EV-147] |
| 10 | Availability, backup and recovery targets (Q-019) | The design assumes platform backups with a 7-day window and no availability target | Customer: Facility Manager | <<to be provided: date>> | We will not claim availability or recovery times; they stay "assumed; not yet tested". [EV-148] |

The 19 non-blocking open questions (for example Q-009: may bookings run back-to-back, and does a cancelled booking free the slot?) are listed in `docs/stories/OPEN-QUESTIONS.md`.

**What happens next** (dates to be agreed; none are recorded in the project documents):
- Engineer: commit the fixes with story IDs, then the verifier re-runs the check on that commit. Owner: Engineer, SA.
- SA: decide on the recurring-booking and check-in code, and confirm the deprecated reminder code can be deleted. Owner: SA.
- Customer: answer the blocking questions above. Owner: Customer, via the SA.
- Engineer and DevOps: build the missing application layers (screens or API, sign-in, database, jobs) story by story, each followed by verification. Owner: Engineer. This is the largest remaining body of work.
- SA and Customer IT: settle the hosting decision before any environment is created. Owner: SA, Customer IT.

---

## 2. What you asked for and where each part stands

Based on requirements v0.4. Changes since the first version are in section 9. All 13 active stories are priority Must. Labels: ✅ done and evidenced; 🟡 in progress or partial; ⚠️ needs your decision; ⛔ blocked or not started.

| Area | Story | Priority | Built | Verified | Deployed | Notes / next action |
|---|---|---|---|---|---|---|
| Find and book | Search available rooms (US-001) | Must | 🟡 Partial: search logic exists; load-test criterion not built | 🟡 Tested only: 3 of 4 criteria have a passing automated test; not independently verified | ⛔ No | Load test (100 users, p95 under 800 ms) needs a test environment and data volume (Q-020). [EV-030] |
| Find and book | Book an available room (US-002) | Must | 🟡 Back-end logic only; no screen | 🟡 6 of 6 criteria verified at back-end level, on uncommitted code; concurrency proven for in-memory data only | ⛔ No | Commit, re-verify; persistence-level concurrency check when the database exists. [EV-031] |
| Manage bookings | Cancel my future booking (US-003) | Must | 🟡 Back-end logic only; no screen | 🟡 5 of 5 criteria verified at back-end level, on uncommitted code | ⛔ No | Commit and re-verify. Open: does re-cancelling a cancelled booking need a rule? [EV-032] |
| Manage bookings | Check in to my booking (US-004) | Must | 🟡 Code exists, built on an unanswered question, no tests, outside the approved plan | ⛔ No | ⛔ No | ⛔ Blocked by Q-002; ⚠️ assumption Q-003 (only the booker may check in). [EV-033] |
| Manage bookings | Release unattended bookings automatically (US-005) | Must | ⛔ Not built (no scheduled job) | ⛔ No | ⛔ No | ⛔ Blocked by Q-002. [EV-034] |
| Room administration | Create a room (US-007) | Must | ⛔ Not started | ⛔ No | ⛔ No | Ready to build. [EV-035] |
| Room administration | Edit a room (US-008) | Must | ⛔ Not started | ⛔ No | ⛔ No | Ready to build. [EV-036] |
| Room administration | Deactivate a room (US-009) | Must | ⛔ Not started | ⛔ No | ⛔ No | ⚠️ Assumption awaiting you: deactivated rooms are hidden from search and booking, no reactivation (Q-006). [EV-037] |
| Room administration | View a room's bookings for a day (US-014) | Must | ⛔ Not started | ⛔ No | ⛔ No | ⛔ Blocked by Q-025; ⚠️ assumption Q-024 (cancelled and released bookings are listed). [EV-038] |
| Platform | Sign in with company SSO (US-010) | Must | ⛔ Not built | ⛔ No | ⛔ No | ⛔ Blocked by Q-012. [EV-039] |
| Platform | Role-based access control (US-011) | Must | 🟡 Partial: owner-only checks exist for booking and cancelling; no roles or admin checks | ⛔ No (the two owner checks are verified under US-002 and US-003) | ⛔ No | Not started as a story. [EV-040] |
| Platform | Audit logging of changes (US-012) | Must | 🟡 Partial: entries written on create and cancel, in memory only | ⛔ No (1 passing test, TC-044, not independently verified) | ⛔ No | ⚠️ Assumption Q-015 (automatic actions logged as "SYSTEM"). [EV-041] |
| Platform | Booking data retention, 2 years (US-013) | Must | ⛔ Not built | ⛔ No | ⛔ No | ⚠️ Assumption Q-016 (hard delete). [EV-042] |

**Not started or blocked by an open decision:** blocked: US-004, US-005, US-010, US-014 (Q-002, Q-012, Q-025); not started: US-007, US-008, US-009, US-013, and most of US-011 and US-012; no target and no test possible: NFR-USA-001 (Q-011). [EV-022, EV-044]
**Removed from this release by change request:** reminders, FR-006 and story US-006, by CR-001. Reminder code still exists in the code base and is to be deleted once the SA agrees. [EV-043]

---

## 3. How we checked it

### 3.1 Tests
| What | Result | How to repeat | As of |
|---|---|---|---|
| Automated tests, working tree | 16 run, 16 passed, 0 failed, 0 skipped | `npm test` (Node.js 22.6.0, no downloads needed) | 2026-12-01; commit `beb4eda` plus uncommitted changes [EV-019] |
| Automated tests, committed code only | 14 run, 13 passed, 1 failed (TC-012, the 30-minute cancellation rule), as exported and run by the verifier | same, on a clean export of `beb4eda` | 2026-12-01 [EV-020] |

These tests cover 15 of the 62 test cases in the backlog; 1 of the 16 tests carries no test-case ID. No sign-in, load, restore, rollback or user-acceptance test exists. [EV-021]

### 3.2 Verification against your requirements
An independent check reads each test, confirms it really tests the criterion, and runs it.

| Scope checked | Verdict | Criteria verified | Gaps found | Report |
|---|---|---|---|---|
| US-002, US-003 (2 of 13 stories) | PASS WITH GAPS | 11 of 11 in scope; 11 of 62 overall | 6 | `docs/verification/VERIFY-feature-US-002-US-003-book-and-cancel-2026-12-01.md`, 2026-12-01 |

The verifier's own conclusion: "Not ready for UAT as it stands." The previous check of the same two stories (2026-11-30) was FAIL: wrong booking limit (4 h instead of 3 h), wrong cancellation cut-off (15 min instead of 30), anyone could cancel anyone's booking, deprecated reminders still ran. Those have been fixed in the working tree, not yet committed. [EV-050, EV-053]

**Gaps and what we are doing about them:**
| # | Gap | Effect on you | Owner | Next action |
|---|---|---|---|---|
| 1 | A check-in function was coded although it depends on unanswered Q-002; it has no tests and no approved story on this branch | Not covered by this check; may need rework once you answer Q-002 | SA (Q-002 to Customer), Engineer | Answer Q-002; move the code to a US-004 branch with tests, or remove it |
| 2 | A weekly recurring-booking function exists with no requirement behind it and no tests; a clash in week 3 leaves weeks 1 and 2 booked | None while no user can reach it; it is scope you did not ask for | SA, with Customer if kept | Remove it, or raise a change request and fix it |
| 3 | Reminder code for the removed reminders (FR-006) is still in the code base. Not reachable in the working tree, but the committed code still schedules a reminder on every booking | None once the fixes are committed | Engineer, SA | Commit the fixes; delete the reminder code when the SA agrees |
| 4 | One test, with no test-case ID, fixes an answer to open question Q-009 (a cancelled booking frees the slot) | Behaviour assumed on your behalf | SA to Customer | Answer Q-009; then tag or delete the test |
| 5 | The fixes are uncommitted: this result applies to the working copy, not to a commit. One earlier commit has no story ID | The result is not yet what you would receive | Engineer | Commit with story IDs; re-run the verification on that commit |
| 6 | Not checkable because not built: sign-in on every request, CI security scan setup, audit retention, and the persistent-storage guarantee against double booking | These protections are unproven | Engineer | Build and re-check with US-010, US-012 and the database story |

[EV-051]

**What the check could not cover:**
- The other 11 stories (51 of the 62 acceptance criteria); US-001's three passing tests were run but not independently verified.
- There is no web layer, so "rejected with HTTP 403" was checked at the back-end function level only (AC-US002-06, AC-US003-04).
- The store is in memory, so the double-booking guarantee (AC-US002-05) is proven only inside one process; the guarantee on a real database is not checked.
- No sign-in, no real environment, no load test, no user-acceptance test. [EV-052]
- The verification reports sit in a folder that git ignores (`docs/verification/`), so a release pipeline checking out the code cannot read them (AQ-013). [EV-005]

### 3.3 Traceability
Every requirement links to stories, acceptance criteria, tests and results in `docs/stories/traceability.csv`. Coverage of the backlog (19 active requirements: 6 functional, 5 business rules, 5 quality, 2 data, 1 integration): 18 of 19 have at least one test case defined (the exception is NFR-USA-001, no target); 7 of 19 have at least one passing verified test; 3 of 19 (FR-003, BRL-001, BRL-003) have every linked criterion verified. A defined test case is not the same as an automated test: 15 of the 62 test cases have one. [EV-054, EV-055, EV-021]

---

## 4. Security

### 4.1 What we designed
| Area | Control | Source | Status |
|---|---|---|---|
| Sign-in | Company single sign-on (Microsoft Entra ID, OpenID Connect); no local login | NFR-SEC-001, ADR-005 | ⛔ Designed only; no sign-in code; failure behaviour awaits Q-012 [EV-060] |
| Who can see/change what | Server-side role check plus ownership check on every action; deny by default; booker taken from the session | NFR-SEC-002, ADR-005 | 🟡 Owner-only checks exist for booking and cancelling (verified at back-end level); roles and admin checks not built [EV-061] |
| Records of changes (audit) | Append-only audit table written in the same transaction; user, time, before and after; kept at least 1 year | NFR-SEC-004, ADR-008 | 🟡 Designed; entries written in memory on create and cancel only; no persistent store; retention not checkable [EV-062] |
| Secrets | Secret vault with managed identities; no secret values in code or pipeline; secrets named, never written down | ADR-011, DEPLOY-PLAN section 7 | 🟡 Designed; infrastructure code written but not validated; text searches found no secrets; no secret scanner has run [EV-063] |
| Data in test environments | Synthetic data only | ADR-012 | ⚠️ Designed; the architecture document says "synthetic / masked" in one place; the plan takes the stricter reading (AQ-020) [EV-064] |

### 4.2 What has been tested
Only these controls have a test result (evidence level 3 or 4):
- Booking for another employee is refused with an error status of 403 (TC-010) and cancelling another employee's booking is refused (TC-014): verified at back-end level, level 4. No web layer, so not tested as HTTP. [EV-061]
- A cancellation writes an audit entry with user, time and before/after status (TC-044): test passed, level 3, in memory only. [EV-062]
Nothing else in this section has a test result. Sign-in on every request (DoD-01) could not be checked because no such layer exists.

### 4.3 Threats
29 threats analysed (STRIDE method, 2026-11-30). Residual risk: 0 high, 8 medium, 21 low. 14 threats have no requirement behind their control yet; they are listed as decisions for you (decisions 7 and 9 in section 1, plus Q-016, Q-019 and AQ-003). These ratings assume the planned controls are built; today only the booking and cancellation ownership checks exist. [EV-065, EV-066]

| Threat | Residual risk | What is needed | Owner |
|---|---|---|---|
| T-002 Session cookie theft or fixation | Medium | Adopt a session baseline (lifetime, idle timeout, logout) (AQ-007) | SA / Customer |
| T-003 Guest or non-employee account treated as an Employee | Medium | Decide guests excluded and app assignment required (Q-013) | SA / Customer |
| T-006 Audit log alterable by a privileged administrator | Medium | Decide whether tamper-evidence is required (AQ-005) | SA / Customer |
| T-018 Booker names and employee ids without classification or legal basis | Medium | Answer Q-016 and Q-025; decide AQ-006 | SA / Customer |
| T-019 Personal data in logs and telemetry | Medium | Decide AQ-006; verify with a log-inspection test | SA |
| T-022 Endpoint flooding, no rate-limit requirement | Medium | Decide internet or corporate-network-only access (AQ-004); adopt AQ-007 | SA / Customer |
| T-024 Sign-in service slow or down, behaviour unspecified | Medium | Answer Q-012 | SA / Customer |
| T-027 Revoked or stale admin role stays valid during a session | Medium | Answer Q-013; set session lifetime (AQ-007) | SA / Customer |

[EV-149]

### 4.4 What we are **not** claiming
- No claim that the system is "secure". We state which controls are designed, which are tested, and which threats are open.
- No independent penetration test, and no secret, dependency, static-analysis or infrastructure scan has been run. [EV-081, EV-068]
- No compliance assessment (for example PDPA). The design is meant to support it; it has not been assessed by your compliance owner, and data classification and region are open (Q-016, AQ-002).
- No control has been deployed or tested in a live or test environment.

---

## 5. Design decisions

| Decision | Status | Effect on you |
|---|---|---|
| Hosting platform: Azure, Southeast Asia (ADR-001) | Proposed; blocked by AQ-001 | All cost and infrastructure assume this; tell us if you mandate another platform or region |
| One web application on a managed platform (ADR-002) | Proposed | One deployable to run and pay for |
| Server-rendered responsive web, no native app (ADR-003) | Proposed | Works on desktop and mobile browsers; native apps are out of scope |
| PostgreSQL as the data store (ADR-004) | Proposed | The database itself prevents double booking |
| Sign-in handled in the application with company roles (ADR-005) | Proposed | Your IT must provide the registrations and roles (AQ-008, Q-013) |
| Concurrency: database constraint plus row lock (ADR-006) | Proposed | Same-moment bookings give exactly one winner (not yet proven on a real database) |
| Scheduled jobs inside the application (ADR-007) | Proposed; blocked by Q-002 | Automatic release timing depends on your answer |
| Audit stored in an append-only table (ADR-008) | Proposed | Not tamper-proof against a database administrator unless you ask for it (AQ-005) |
| Source of the booker name (ADR-009) | Proposed; blocked by Q-025 | Decides whether a new personal-data table or a new integration is needed |
| Monitoring and alerts (ADR-010) | Proposed | Alerts need named recipients (AQ-010) |
| Secrets and configuration in a vault (ADR-011) | Proposed | Your team names secret owners |
| Three environments, approval before production (ADR-012) | Proposed | A named approver group is required |
| Backup and recovery: platform point-in-time restore, one region (ADR-013) | Proposed | No recovery time or availability target is promised (Q-019) |
| Infrastructure as code: Terraform (ADR-014) | Proposed | Can be replaced if you mandate another tool |
| Pipeline: GitHub Actions (ADR-015) | Proposed | Can be replaced if you mandate another tool (AQ-003) |
| Build artifact store and retention (ADR-016) | Proposed | The time we can keep older versions for rollback must be set (AQ-019) |

Decisions marked *Proposed* are our recommendation and need your confirmation before we rely on them in production. 0 of 16 are accepted. [EV-018, EV-070]

---

## 6. Deploying and running it

Nothing below has run. The infrastructure code, pipeline and runbook are written but have not been formatted, validated, planned or applied, because the required tools were not installed and no cloud account was involved. [EV-081]

| Item | Plan | Evidence it works |
|---|---|---|
| Environments | dev, test and prod, each with its own database and vault, in Southeast Asia (assumed, AQ-001/AQ-002) | None exist [EV-080] |
| Release process (build once, promote, approval before production) | One build per commit, promoted dev, test, prod; named approval before prod; a gate stops release unless the latest verification is PASS for that commit | Pipeline has never run; the gate script was tested locally in 4 cases (stops on the real FAIL report; passes on a PASS report for the same commit; stops on a different commit; stops with no report) [EV-082, EV-083] |
| Automated checks in the release pipeline | Secret, dependency, static and infrastructure scans; load test; restore test | Not yet run. 4 steps are disabled (database migration, integration tests, load test, restore test). Terraform, tflint, checkov, actionlint, shellcheck, gitleaks and a database client were not available [EV-082] |
| Rollback | Redeploy the previous build; in production swap back the staging slot | Not yet rehearsed. The test environment has no slot, so the production method cannot be rehearsed there (AQ-015) [EV-084] |
| Backup and restore | Platform point-in-time restore, 7-day window assumed, one region | Assumed; not yet tested. Restore never run. No recovery-time or recovery-point target exists (Q-019) [EV-085] |
| Monitoring and alerts | Alerts for missed jobs, failed requests, sign-in failures, database connection failures | Not deployed. The application does not yet emit the events the alerts need (AQ-018) [EV-086] |
| Operations guide | `docs/deployment/RUNBOOK.md` | Draft, not rehearsed; operator, approver and on-call contacts not named [EV-087] |

Note on currency: the deployment plan is dated 2026-11-30. It was written before the 2026-12-01 verification and fixes, and some of its statements are stale: it cites the earlier FAIL report, says the code still has the 4 h and 15 min values, and says there is no Git history. We report its verdict as written. The facts that decide it (no deployable application, all ADRs proposed, no environments, blocking questions open) are not changed by the newer evidence, but the SA should have the plan refreshed before it is relied on. [EV-089]

### Go-live conditions
| # | Condition | Met? | What closes it | Owner |
|---|---|---|---|---|
| 1 | Verification PASS for the release commit | No | Commit the fixes; verify all 13 stories on the release commit; keep the report where the pipeline can read it | Engineer, SA |
| 2 | Requirements approved and backlog generated from that version | Yes | Open point: SA review of the backlog is still pending | SA |
| 3 | Every design decision the release depends on is accepted | No | 0 of 16 accepted | SA, Customer |
| 4 | No open blocking question | No | 4 backlog questions and 6 architecture and deployment questions are blocking | SA, Customer |
| 5 | Manual prerequisites done (16 listed) | No | None is done or confirmed | see deployment plan section 8 |
| 6 | All pipeline gates exist, are enabled and passed on this commit | No | Pipeline never run; 4 steps disabled | Engineer |
| 7 | Restore test and rollback rehearsed in test | No | Nothing deployed; test tier has no slot (AQ-015) | Engineer, Operator |
| 8 | List of items to pin before first run is empty | No | 17 items listed (33 pin markers in the code) [EV-088] | Engineer |
| 9 | Infrastructure code validated by tools that actually ran | No | Tools not installed | Engineer |
| 10 | Customer user-acceptance sign-off recorded | No | No environment exists | Customer: Facility Manager, Example Co. |
| 11 | Production approver group and on-call contacts named | No | Not named (AQ-010) | Customer, SA |
| 12 | Budget alert and cost guardrails in place | No | Written, not deployed | Cloud admin <<to be provided: name>> |

(An additional condition from the project rules — "there is a deployable application" — is not met: no web layer, sign-in, data store or jobs exist, and there is no start script.) [EV-012]

**Result: 1 of 12 met — NOT READY** [EV-015, EV-090 to EV-101]

---

## 7. Cost

| Item | Estimate | Basis | Not included / unverified |
|---|---|---|---|
| Monthly cloud running cost, three environments | USD 137 to 225 per month (low to expected case). Production alone: USD 90 to 151 | Cost estimate dated 2026-11-30, public provider price list, Azure Southeast Asia; assumes the unconfirmed hosting proposal (ADR-001) [EV-110, EV-111] | 4 of 18 line items not price-verified and excluded (outbound data, private DNS zones). Also excluded: identity licences, support plans, taxes, resilience options, load-test tooling, pipeline fees, domain and certificates. Prices were read through a page-reading tool and should be re-checked in the provider calculator [EV-112, EV-113, EV-114]. Unpriced effects: separate log workspace per environment (AQ-017), a test tier with slots (AQ-015) |
| One-off and ongoing delivery cost | <<to be provided: SA>> | No delivery-cost figure exists in the project documents [EV-115] | |

---

## 8. How AI was used

AI tools helped produce the following deliverables, under the direction of <<to be provided: accountable System Analyst>>. This table records only what the project documents say; where they are silent, it says so.

| Deliverable | AI-assisted? | Human review | Status |
|---|---|---|---|
| Requirements analysis and backlog | Backlog: produced by the `/requirements-to-stories` workflow step (header of the open-questions file); AI use not stated in words <<to be provided: SA to confirm>>. The requirements document is authored by "Demo SA" | Requirements approved by the customer's Facility Manager on 2026-11-30. Backlog SA review: **pending** | Requirements approved; backlog not yet signed off [EV-121, EV-122] |
| Architecture and decisions | Yes (recorded: AI-assisted, Claude) | SA review: **pending**; all decisions Proposed | Proposed [EV-120] |
| Code and tests | Not stated in the project documents <<to be provided: SA to confirm>> | SA review of the code changes: not recorded; **pending** | Uncommitted [EV-004, EV-124] |
| Verification | Not stated in the project documents <<to be provided: SA to confirm>> | SA decisions on the 11 listed follow-up actions: not recorded; **pending** | PASS WITH GAPS [EV-124] |
| Deployment setup | Yes (recorded: AI-assisted, Claude) | SA review: **pending** | Not validated [EV-120] |
| This report | Yes | SA review: **pending** | Draft for SA |

- A named accountable person is required for every deliverable. The documents record the SRS author ("Demo SA") but not an accountable owner for each deliverable: <<to be provided: SA>>.
- Your data and credentials: no document records an arrangement about what AI tools may receive. <<to be provided: SA and Customer to agree and record this>> [EV-123]
- Output is checked by automated tests (16 passed) and an independent verification step (PASS WITH GAPS, 2 of 13 stories). A person's review before it reaches you has **not** yet happened for the items marked pending above.

---

## 9. Changes since the first version

| CR | Date | What changed | Effect on scope, cost, schedule |
|---|---|---|---|
| CR-001 (requirements v0.3 to v0.4) | 2026-11-30 | Cancellation cut-off defined as 30 minutes before start (BRL-003, answers Q-001). Maximum booking length reduced from 4 h to 3 h (BRL-001). Room attributes completed (FR-005). Rule added: a room with future bookings cannot be deactivated (BRL-005, partly answers Q-006). Reminders removed from this release (FR-006). Admin daily booking view added (FR-007). | Scope: US-006 deprecated (2 criteria, 2 tests); new US-014 (4 criteria, blocked by Q-025); new criteria added to US-003, US-007, US-008, US-009; US-003 unblocked. Cost and schedule effect: <<to be provided: SA>> [EV-130, EV-131] |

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
| US / EP | user story / group of stories (epic) |
| AC / TC | acceptance criterion (what "done" means) / test case |
| FR / NFR / BRL | functional requirement / quality requirement / business rule |
| DATA / INT | data requirement / integration requirement |
| Q / AQ / NQ | open question (from analysis / architecture and deployment / build) |
| ADR | design decision record |
| T | threat |
| CR | change request |
| DoD | definition of done, the checks every story must pass |
| SRS | the requirements document (`docs/REQUIREMENTS.md`) |
| EV | claim number in the evidence index |

## Appendix B — Evidence index
Every number and status above is listed in `docs/delivery/EVIDENCE-INDEX.csv` with its source file, locator, evidence level and date.
