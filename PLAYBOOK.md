# Playbook — Running the Kit on Your First Real Project

This is the walkthrough for a pilot customer. It assumes you are the accountable System Analyst (SA) and Claude Code does the volume work. The kit has been tested on one small sample project only. Treat the pilot as the real test, and expect to fix things.

## 0. Before you start (once)

**Protect the business**
- **Keep the kit in storage you own.** If your copy lives in an employer's OneDrive, SharePoint or repository, move it to your own personal storage and work from there. Read your employer's outside-work and IP policy first, and ask HR or legal if unsure. Never reuse employer templates, documents, code or internal tools (including any work-provided skills or MCP tools) on customer work.
- **Get a contract template reviewed by a lawyer once.** It should cover: scope = the approved SRS; change control = change requests (CR) with cost and schedule effect; acceptance = UAT sign-off; warranty period; IP ownership; liability limits; data protection; and a clause that discloses AI use and where customer data may and may not go. This playbook is not legal advice.
- **Agree data handling in writing before you start.** The customer decides what may be given to AI tools. Use synthetic data in all non-production environments.

**Tooling**
- Claude Code, git, and the toolchain of the project's language.
- Install the validators the skills will otherwise report as "not run": your IaC tool and its linter, a workflow linter, a secret scanner, a dependency scanner. The skills never download tools by themselves, so without these the deployment files stay unvalidated.
- A tracked place for evidence. Verification reports and the deployment plan must be in git (or a build artifact) so the production gate can read them.

**Pick a pilot** that is small, low-risk, internal-facing, with a friendly customer who will give honest feedback and can answer questions within days. Avoid: payments, health or regulated data, legacy integrations you can't test, and customers who can't name an owner for decisions. Offer a discount in exchange for a reference and permission to learn.

## 1. Set up the project (30 minutes)

Create the project repo, then copy the rulebook and skills into it. Replace the paths with yours.

```powershell
Copy-Item -Recurse "<kit>\.claude" "<project>\.claude"
```

```powershell
Copy-Item "<kit>\CLAUDE.md" "<project>\CLAUDE.md"
```

```powershell
Copy-Item "<kit>\docs\templates\REQUIREMENTS.md" "<project>\docs\REQUIREMENTS.md"
```

Open the project folder in Claude Code. Fill in section 9 of `CLAUDE.md` (stack, test command, accountable SA). Add the test-tagging convention from `.claude/skills/verify-against-requirements/references/` to your habits: every test name carries its `[TC-###]`.

## 2. Phase by phase

### Phase 1 — Requirements (your core skill)
1. Run the paid Discovery with `docs/templates/DISCOVERY-GUIDE.md`: four short sessions, one notes file per session. Then `/discovery` drafts the Discovery Report, the SRS and the proposal. Review every line, fill your prices, and present it. You own the content and every number in it.
2. Once the customer signs the SRS, `/requirements-to-stories` → stories, acceptance criteria, test cases, traceability, and `OPEN-QUESTIONS.md`.
3. **Check:** every question is something a person would genuinely have to decide. Take the blocking ones to the customer. Put the answers into the SRS (never into the backlog directly), raise the version, and re-run. IDs stay stable.
4. **Gate:** customer approves the SRS (record name and date in the SRS). Don't start building on an unapproved SRS except for exploratory spikes.

### Phase 2 — Architecture
1. `/design-architecture` → ARCHITECTURE, ADRs, threat model, cost estimate.
2. **Check:** options and trade-offs make sense for this customer; nothing is over-engineered; every price has a source or is marked unverified; every threat has a mitigation or a question.
3. Ask the customer the architecture questions (hosting platform, network exposure, who owns identity tenant and test accounts, who operates it, who gets alerts).
4. **Gate:** you set each ADR to `Accepted` yourself, with date. Use the cost estimate for your quote and add a margin for the unverified lines.

### Phase 3 — Build and verify loop (repeat per story or small batch)
1. `/implement-story US-###` for stories that are Ready or ⚠ Assumed.
2. **You review the diff and run the tests yourself.** Focus on: ownership checks on every record access, validation, audit entries, business values vs the SRS, no secrets, no scope creep. Then **you** commit with `US-###: … (BRL-###)`. The AI doesn't commit.
3. `/verify-against-requirements` on the committed branch.
4. If gaps: `/implement-story --from-report <report>`, review, commit, verify again.
5. Decide every item the verifier lists for your decision (scope creep, blocked-built, judgement calls). Write each decision down.
6. **Gate:** no `Failing`, `Mismatch` or reachable deprecated behaviour on Must stories. Run a customer demo every sprint.

### Phase 4 — Deployment preparation (start once the hosting ADR is accepted)
1. `/deploy-plan` → infrastructure code, pipeline, deployment plan, runbook, readiness verdict.
2. **Check:** run the validators the report lists as "not run"; replace every `<<PIN: …>>` marker with a verified version; confirm the manual prerequisites with their owners (identity registrations, subscriptions, approver group, secret values).
3. Deploy to dev and test **yourself or with the customer's cloud admin**, using your own cloud identity. The AI never deploys.
4. Rehearse rollback and a database restore in the test environment and keep the evidence. Run the load test if the SRS has a performance target.
5. **Gate:** UAT signed by the customer.

### Phase 5 — Go-live
1. Re-run `/deploy-plan` so the readiness verdict reflects reality. All 13 conditions in `CLAUDE.md` section 6 must be true. If any is not, you're not ready; tell the customer why.
2. The **named approver** releases production. Run the pipeline, watch the smoke tests, keep the evidence.
3. Hand over: runbook walk-through with the customer's operator, access list, secrets inventory, who gets alerts.

### Phase 6 — Reporting (every milestone, not only at the end)
- Run `/delivery-report` weekly or at each milestone. Interim reports build trust. They show the customer where things really are.
- **Review before sending.** Fill every `<<to be provided>>`, confirm the AI-use section matches what actually happened, and decide what leaves your hands. The skill never sends anything.
- Final report only when the readiness verdict is READY and verification is PASS for the release commit.

## 3. What to review yourself, always

Requirements wording and numbers · ADR acceptance · authorization and ownership code · database migrations and roles · infrastructure code and permissions · pipeline permissions and secrets handling · the production approval · every statement in a customer-facing document.

## 4. Habits that keep the evidence honest

- Commit before you verify; the verifier will otherwise report uncommitted state.
- Never edit an approved SRS or an accepted ADR in place. Raise a CR or supersede.
- Every change request: update the SRS with its CR ID, re-run `/requirements-to-stories`, then re-verify. Quote cost and schedule effect.
- Keep one list of open questions and review it every week with the customer.
- Keep the evidence in git and the report's evidence index current.
- Never paste customer data, credentials or personal data into any AI tool.

## 5. Where it will probably break (be ready)

| Likely problem | What to do |
|---|---|
| Larger codebase than the sample; the AI loses context | Run skills per module or per story batch; keep stories small; keep `CLAUDE.md` and the architecture current so context is cheap to reload |
| A skill does something wrong or too much | Stop, fix the instruction in the skill, and add a case to its answer key. This is how the kit improves. |
| Customer can't answer questions quickly | Keep building the unblocked stories; mark assumptions; don't guess the answer |
| Stack the kit hasn't seen (mobile, data pipelines, heavy UI) | The skills are stack-agnostic on paper but tested only on a small Node module. Expect to add stack-specific rules. |
| IaC and pipeline fail on first real run | Normal. They were never executed during testing. Fix, then record what you learned in the skill. |
| Customer asks for something outside the SRS | Raise a CR. Don't absorb it silently. |

## 6. What to measure in the pilot

Time per phase · defects found by the verifier vs. found in UAT vs. found in production · number of change requests · number of questions raised and how long each took to answer · hours of your own review per story · cloud cost vs. the estimate · customer's satisfaction after each demo. These numbers become your sales evidence and your pricing.

## 7. Command reference

| When | Command |
|---|---|
| Turn Discovery notes into report, draft SRS and proposal | `/discovery` |
| Analyse requirements, build the backlog, re-run after a CR | `/requirements-to-stories` |
| Design | `/design-architecture` |
| Build a story | `/implement-story US-###` |
| Fix verification findings | `/implement-story --from-report docs/verification/<file>.md` |
| Check a branch or release | `/verify-against-requirements` |
| Plan deployment and readiness | `/deploy-plan` |
| Customer report | `/delivery-report` |
