# AI-Power-Agents
The plan is to start a small solutions agency, run as a side pilot, for Thai SMEs that have a business problem but no technology knowledge

# Delivery Kit

**Start here:** [PLAYBOOK.md](PLAYBOOK.md) is the walkthrough for running the kit on a first real project. [CLAUDE.md](CLAUDE.md) is the rulebook to copy into every project.

Reusable template for AI-assisted application delivery (SA → Build → Deploy).

## Contents

| Path | Purpose |
|---|---|
| `docs/templates/REQUIREMENTS.md` | SRS template with stable IDs (BO, ACT, FR, BRL, NFR, DATA, INT, CON, ASM, RPT) |
| `docs/examples/REQUIREMENTS.example.md` | Sample SRS v0.3 with intentional ambiguities (answer key: `EXPECTED-FINDINGS.md`) |
| `docs/examples/REQUIREMENTS.example.v0.4.md` | Same SRS after change request CR-001, for testing re-runs (answer key: `EXPECTED-FINDINGS-CR.md`) |
| `docs/examples/stories/` | Sample backlog output after the CR-001 re-run (v0.4, Approved). Shareable with customers. |
| `docs/examples/stories-run1/`, `stories-run2/` | Earlier test outputs: run 1 is before the fixes, run 2 is the v0.3 baseline |
| `.claude/skills/requirements-to-stories/` | Skill: SRS → epics, user stories, Given/When/Then ACs, test cases, traceability |
| `.claude/skills/design-architecture/` | Skill: approved SRS + backlog → architecture doc (C4/Mermaid), ADRs, STRIDE threat model, sourced cost estimate |
| `docs/examples/architecture/` | Sample architecture output for the v0.4 SRS (13 ADRs, 29 threats, cost estimate). Answer key: `EXPECTED-FINDINGS-ARCH.md` |
| `.claude/skills/deploy-plan/` | Skill: architecture → IaC, CI/CD pipeline with gates, deployment plan, rollback design, runbook, and an honest READY / NOT READY verdict. Plans only; never deploys |
| `docs/examples/deploy-output/` | Sample output (Terraform, GitHub Actions, plan, runbook). Verdict is NOT READY by design. Answer key: `EXPECTED-FINDINGS-DEPLOY.md` |
| `docs/examples/verify-after-fix/` | Re-verification of the engineer's fixes: verdict moved FAIL → PASS WITH GAPS (the first FAIL report is in `sample-app/docs/verification/`) |
| `.claude/skills/implement-story/` | Skill: stories (or a verification report's findings) → tested, tagged code. Test-first, stays in scope, never answers open questions, no commits |
| `docs/examples/implement-output/` | Sample result of fixing the sample app's FAIL report: `changes.patch` + implementation report. Answer key: `EXPECTED-FINDINGS-IMPLEMENT.md` |
| `docs/templates/RATES.md` | Thailand pricing assumptions (day rates, effort model, Discovery fee, retainers, cloud, VAT/withholding). Copy to `docs/discovery/RATES.md` and set your own numbers |
| `docs/templates/DISCOVERY-GUIDE.md` | How to run a paid Discovery: sessions, plain-language questions, notes format |
| `.claude/skills/discovery/` | Skill: workshop notes → Discovery Report, draft SRS and Build + Run proposal |
| `docs/examples/discovery-notes/`, `discovery-output/` | Sample workshop notes (fictional tutoring centre, with planted traps) and the skill's output. Answer key: `EXPECTED-FINDINGS-DISCOVERY.md` |
| `CLAUDE.md` | The rulebook. Copy it into every customer project root and fill in section 9 |
| `.claude/skills/delivery-report/` | Skill: assembles the customer-facing Delivery Report from project evidence. `references/claims-guide.md` limits every statement to what the evidence supports |
| `docs/examples/delivery-report-output/` | Sample interim report + evidence index for the sample project (honest by design: 2 of 13 stories verified, nothing deployed). Answer key: `EXPECTED-FINDINGS-REPORT.md` |
| `.claude/skills/verify-against-requirements/` | Skill: verify a branch/release against the backlog: AC verdicts, rule values vs SRS, scope creep, deprecated code, DoD evidence |
| `docs/examples/sample-app/` | Git repo with a feature branch containing planted defects, for testing the verify skill (answer key: `EXPECTED-FINDINGS-VERIFY.md`) |

## Workflow

1. Copy `docs/templates/REQUIREMENTS.md` to `docs/REQUIREMENTS.md` in the customer project and fill it in from workshops.
2. In Claude Code (opened in the project folder), run:
   ```
   /requirements-to-stories
   ```
   or point it at a specific file:
   ```
   /requirements-to-stories docs/examples/REQUIREMENTS.example.md
   ```
3. Review `docs/stories/OPEN-QUESTIONS.md` and resolve the questions with the customer.
4. Update the SRS, get it approved, and re-run. Existing story IDs are preserved.
5. Hand `docs/stories/STORIES.md` and `traceability.csv` to the build and QA phase, and share the traceability matrix with the customer as evidence. Add the test-tagging convention (`.claude/skills/verify-against-requirements/references/test-tagging-convention.md`) to the project's `CLAUDE.md`.
6. Before UAT, run `/verify-against-requirements` on the branch or release. Only a **PASS** goes to the customer. The report in `docs/verification/` is your sign-off evidence.

