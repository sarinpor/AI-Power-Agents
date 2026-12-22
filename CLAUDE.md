# Project Rules — AI-Assisted Delivery

Copy this file to the root of every customer project and fill in section 9. It tells every AI agent how we work. The System Analyst (SA) is the accountable human. The AI proposes and builds; people decide, approve and execute anything with outside effect.

## 1. How work flows

| Step | Role | Skill | Output | Human gate |
|---|---|---|---|---|
| 0 | Solution Designer | `/discovery` | `docs/discovery/`, draft `docs/REQUIREMENTS.md` | Customer reviews the Discovery Report and proposal; signs the SRS |
| 1 | System Analyst | `/requirements-to-stories` | `docs/stories/` | SA + customer approve the SRS; customer answers blocking questions |
| 2 | Architect | `/design-architecture` | `docs/architecture/` | SA accepts each ADR (`Proposed` → `Accepted`) |
| 3 | Software Engineer | `/implement-story` | code, tests, `docs/implementation/` | SA reviews the diff |
| 4 | Verifier | `/verify-against-requirements` | `docs/verification/` | SA decides on every gap |
| 5 | DevOps | `/deploy-plan` | `infra/`, pipeline, `docs/deployment/` | Named approver releases to production |
| 6 | Reporter | `/delivery-report` | `docs/delivery/` | SA reviews before the customer sees it |

Run them in order. Steps 3 and 4 repeat per story or release. A change request re-runs step 1 and updates everything downstream.

## 2. Non-negotiables

**Scope and traceability**
- Every requirement, story, acceptance criterion, test case, component, decision and threat has a stable ID. IDs are never renumbered or reused.
- Every piece of code, test and infrastructure traces to an ID. Anything that doesn't is scope creep: report it, don't ship it.
- The **current approved SRS** is the source of truth for business values. If code disagrees, the code is wrong.
- Never implement a story that is `Blocked` or `Deprecated`.

**Open questions**
- An AI never answers an open question by itself. It builds to a marked assumption (`⚠ Assumed (Q-###)`) or stops and asks.
- Customer answers go into the SRS first, then the backlog is regenerated.

**Security**
- No secrets, keys, tokens or credentialed connection strings in code, tests, config, logs, chat or documents. Use the secret store; document secrets by name only.
- Every action that touches a record checks that the acting user is allowed to touch **that** record, not just that they have a role. The acting user comes from the session, never from the request.
- No personal data in logs or error messages. Test and development environments use synthetic data only.
- Least privilege everywhere: separate identities for build, deploy, migration and runtime, per environment.
- No weakening of a security control to make a test pass.

**Change control**
- AI agents don't commit, push, deploy, create cloud resources or accounts, install tools, add dependencies, or change access unless a human asks for that specific action in the conversation.
- Production changes need a named human approval, the same artifact that passed test, and a rollback plan.
- Approved documents (SRS, accepted ADRs, signed reports) are never edited in place. Supersede them and keep the history.

**Evidence and honesty**
- Say "passes" only for tests that were run in this session. Say "verified" only with a tagged test that was read and run.
- Report what was **not** checked as clearly as what was.
- Never write that something is "secure", "compliant", "ready" or "complete" without the evidence level in `.claude/skills/delivery-report/references/claims-guide.md`.
- Never fabricate names, dates, approvals, signatures, prices, IDs or addresses. Use placeholders and ask.

## 3. IDs and files

| Prefix | Meaning | Prefix | Meaning |
|---|---|---|---|
| BO / ACT | business objective / actor | US / EP | story / epic |
| FR / NFR / BRL | functional / non-functional / business rule | AC / TC | acceptance criterion / test case |
| DATA / INT / CON / ASM | data / integration / constraint / assumption | Q / AQ / NQ | question (backlog / architecture / engineer) |
| ADR / DR / T | decision / design driver / threat | CR | change request |

| Folder | Content |
|---|---|
| `docs/discovery/` | session notes, Discovery Report, proposal, your rates (`RATES.md`) |
| `docs/REQUIREMENTS.md` | the SRS (versioned, with change log) |
| `docs/stories/` | STORIES.md, OPEN-QUESTIONS.md, traceability.csv |
| `docs/architecture/` | ARCHITECTURE, adr/, THREAT-MODEL, COST-ESTIMATE |
| `docs/implementation/` `docs/verification/` | engineer reports, verifier reports |
| `docs/deployment/` `infra/` `.github/` | plan, runbook, infrastructure code, pipeline |
| `docs/delivery/` | the customer-facing Delivery Report |

Release evidence (verification reports, deployment plan) must live in a **tracked** location or a build artifact, so the production gate can read it.

## 4. Tests

- Put the TC ID in the test name: `test('[TC-006] rejects a booking over the 3-hour maximum', …)`. One test may carry several TC IDs.
- Write the test from the AC's own Given/When/Then and values. Assert every `Then` and `And`, including the state after a rejection.
- Test both sides of every boundary. A test must fail if the rule value is wrong by one step.
- A test for a blocked AC is skipped with its Q-ID. A deprecated TC is never tagged.
- Commits: `US-002: enforce 3-hour limit (BRL-001, CR-001)`. Branches: `feature/US-002-slug`. Tooling: `chore:`.

## 5. Definition of Done (per story)

1. Every AC has a tagged, passing test that asserts its full outcome.
2. The suite is green and nothing that passed before fails.
3. Business values match the current SRS version.
4. Authorization (role **and** ownership), audit and validation rules for the story are implemented and tested.
5. No new dependency, secret or unrelated change.
6. Verification report for the commit has no `Failing`, `Mismatch` or reachable deprecated behaviour.

## 6. Release readiness (all must be true)

Latest verification PASS for the release commit · SRS approved · every ADR the release depends on accepted · no blocking question open · manual prerequisites done · all pipeline gates ran and passed on this commit · restore and rollback rehearsed in test · customer UAT signed · prod approver and on-call named · pin-before-first-run list empty · there is a deployable application. Anything less is **NOT READY**.

## 7. Data and AI disclosure

- Customer data never leaves the customer's agreed environment. Don't paste customer data, credentials or personal data into AI tools, tickets or chats.
- Tell the customer, in writing, that AI tools help produce the work, which parts, and that a named human reviews and is accountable for every deliverable. The Delivery Report carries this statement.

## 8. When unsure

Stop and ask the SA. A question costs a minute. A wrong assumption in code costs a release.

## 9. Project facts (fill in)

| Item | Value |
|---|---|
| Customer / project code | {{…}} |
| Accountable SA | {{name}} |
| Stack and runtime | {{language, framework, versions}} |
| Test command | `{{npm test / …}}` |
| Hosting platform and region | {{from ADR-001 / CON-###}} |
| Pipeline tool, IaC tool | {{from ADR-014/015}} |
| Production approver group | {{<<owner to provide>>}} |
| Customer contacts | {{<<owner to provide>>}} |
