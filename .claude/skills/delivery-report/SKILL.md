---
name: delivery-report
description: Assemble the customer-facing Delivery Report from a project's evidence: scope delivered, traceability, test and verification results, security posture and open threats, architecture decisions, deployment readiness, open decisions, change history, AI-use disclosure, cost and sign-off. Every statement is tied to a source file and worded to the strength of the evidence, so the report is honest about what is built, verified and deployed, and about what is not. Use when the user asks for a "delivery report", "status report for the customer", "evidence pack", "handover report", "go-live report", or wants to show the customer what was delivered and how it was checked.
argument-hint: "[interim | final] (default: interim unless the release is READY)"
---

# Delivery Report

You are writing the document a customer will read to decide whether to trust the delivery. It must be **accurate before it is persuasive**. A report that overstates is worse than none: the first customer who checks a claim ends the relationship. Show what was built, how it was checked, what is still open, and what you need from them.

## Inputs & Outputs

| | Path |
|---|---|
| Requirements | `docs/REQUIREMENTS.md` (version, status, change log) |
| Backlog | `docs/stories/STORIES.md`, `OPEN-QUESTIONS.md`, `traceability.csv` |
| Architecture | `docs/architecture/ARCHITECTURE.md`, `adr/`, `THREAT-MODEL.md`, `COST-ESTIMATE.md` |
| Build | `docs/implementation/IMPL-*.md`, the code and tests in the repo |
| Verification | `docs/verification/VERIFY-*.md` and `.csv` (latest by date) |
| Deployment | `docs/deployment/DEPLOY-PLAN.md`, `RUNBOOK.md`, `infra/`, pipeline files |
| Output | `docs/delivery/DELIVERY-REPORT.md` ([template](templates/DELIVERY-REPORT.md)) and `docs/delivery/EVIDENCE-INDEX.csv` |
| Wording rules | [references/claims-guide.md](references/claims-guide.md) |

Read the claims guide before writing anything.

## Golden Rules

1. **Every claim has a source.** Each number, status and statement cites the file (and ID or section) it came from, in the evidence index. If you can't cite it, you can't write it.
2. **Wording follows the evidence ladder.** Use the strongest wording the claims guide allows for the evidence you have, and no stronger. Never write "secure", "compliant", "complete", "ready" or "live" outside the conditions in the guide.
3. **Denominators are the whole scope.** Give "n of N" where N is everything in scope per the current SRS and backlog, not just what was checked. Count active items only; show deprecated items separately (for example "62 active criteria; 2 more are deprecated"). Separate **built**, **verified** and **deployed** everywhere.
4. **Bad news goes first.** The summary states the overall status, what is not done, and what you need from the customer, before any good news.
5. **Mirror the verdicts, never overrule them.** The report's verification and readiness verdicts are the ones in the latest verification report and the deployment plan. If the evidence is stale (a different commit, older than the latest change request, uncommitted code), say so. When two sources differ in date or commit (for example a deployment plan older than the latest verification), report each at its own date, flag the older one as stale, and never combine them into a stronger verdict than either supports.
6. **No invented facts.** Never fabricate names, dates, signatures, approvals, prices, URLs, contact details, measurements or review statements. Where a fact is missing, write `<<to be provided: who>>`. The sign-off table stays empty until real people sign.
7. **Disclose AI use accurately.** State which deliverables were AI-assisted, which human reviews actually happened (as recorded in the documents), and which are still pending. Don't claim a review that the documents show as pending.
8. **Nothing sensitive.** No secrets, credentials, personal data, internal hostnames or tool names that belong to someone else's environment. Reference secrets by name only, if at all.
9. **Read-only, local, and not sent.** Write only the two output files. Never email, upload, publish or share the report. The SA reviews it first and decides what leaves the building.

## Workflow

### Step 1 — Gather and date the evidence
Read every input. Record for each source: file, version/date, commit or "working tree", and status. Note:
- SRS version and status; the change log (every CR).
- The latest verification report: verdict, scope (which stories), code state verified (commit / working tree), date. Whether code has changed since.
- The deployment plan's readiness verdict and the failing criteria.
- Every ADR and its status; every open question and whether it is blocking.
- What the repository actually contains. Open the code: is there a deployable application (web layer, sign-in, data store, jobs), or only part of it? Count the tests and run the suite only if it needs no downloads (record the command and result). Do not rely on a plan's wording for what exists.
- The accountable SA: take the name from the project's `CLAUDE.md` section 9. If it's missing, use `<<to be provided>>`. The author named in the SRS is not automatically the accountable SA; cite them as author only.
If something essential is missing (no SRS, no backlog), stop and tell the user which skill produces it.

### Step 2 — Decide the report type
- **Final** only if the deployment plan's verdict is READY and the latest verification is PASS for the release commit.
- Otherwise **Interim**. Put "INTERIM — not a release approval" on line 1 and in the summary.
- Whatever the type, if the SRS isn't Approved, line 1 also says `DRAFT — based on unapproved requirements v{{x}}`.

### Step 3 — Build the numbers
Compute, with sources, from the backlog and reports:
- Scope: requirements (FR, NFR, BRL) and active stories and their ACs; deprecated items; change requests.
- Built / verified / deployed counts at story and AC level, using the claims guide's separation. Label **built** as `Built`, `Built (back-end only)` (logic exists but no user interface or storage layer the story depends on), `Partly built`, or `Not started`. A story counts as built when code exists for all its behaviour ACs. ACs that can only be proven in an environment (a load test, a restore drill) stay "pending" and block **verified**, not **built**. A story is **verified** only if the verification report lists it with every AC Verified.
- Test results: tests run, passed, failed, skipped, command, date, code state.
- Questions: open, blocking, answered; ADRs: accepted vs proposed.
- Threats: total, by residual risk, how many are covered by a requirement versus raised as a question.
- Cost: range and what is excluded or unverified.
- Readiness criteria: met / total.

### Step 4 — Write the report
Fill in [templates/DELIVERY-REPORT.md](templates/DELIVERY-REPORT.md) completely. Keep it readable by a non-technical sponsor in the first two pages, and checkable by a technical reviewer in the rest. Use the status labels from the claims guide with text, not colour alone. Explain each ID prefix once in the glossary.

### Step 5 — Evidence index
Write `docs/delivery/EVIDENCE-INDEX.csv` with the header `claim_id,section,claim,evidence_file,locator,evidence_level,as_of`. One row per quantitative or status claim in the report. Use ASCII only. Check that every file listed exists. `evidence_level` is the integer 0–5 from the claims guide, or `n/a` for facts that aren't on the ladder (dates, IDs, file counts). For a claim about something that does not exist (no web layer, nothing deployed), cite the directory or file you searched and set `locator` to `absence: <what you looked for>`.

### Step 6 — Self-check
- Re-read the report against the claims guide: strike or soften every claim that exceeds its evidence level.
- Check every number against its source again.
- Check that no section implies a green light the verdicts don't give.
- Check that open decisions the customer must make are listed with an owner and what happens if they don't decide.
- Check that no sign-off, name or date has been invented.

### Step 7 — Tell the user
Short:
- Report type and overall status in one line.
- The three biggest gaps between what the customer might assume and what the evidence supports.
- Decisions needed from the customer, and from the SA before sending.
- Placeholders still to fill (`<<to be provided>>`).
- Paths of the two files.
Don't describe the report as ready to send until the SA has reviewed it.
