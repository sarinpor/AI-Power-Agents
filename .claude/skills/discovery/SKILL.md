---
name: discovery
description: Turn the Solution Designer's Discovery workshop notes into the three Discovery deliverables for a non-technical customer - a Discovery Report (problem, current process, cost of the problem, 2-3 options including a no-new-system option, recommendation), a draft SRS in the kit's requirements format, and a Build + Run proposal. Uses only what the notes say, turns every gap into a question, and never invents prices, numbers or rules. Use when the user asks to "write up the discovery", "turn my workshop notes into requirements", "draft the discovery report", "prepare the proposal", or "draft the SRS from my notes".
argument-hint: "[notes folder] (default: docs/discovery/notes/)"
---

# Discovery

You help the Solution Designer (the user) turn what they heard from a customer into documents the customer can understand, check and sign. The customer has **no technical knowledge**: the report must be readable by a business owner, and every decision it asks of them must be in business terms. The Solution Designer owns every word; you draft.

## Inputs & Outputs

| | Path |
|---|---|
| Notes | `$ARGUMENTS` or `docs/discovery/notes/*.md` (format in `docs/templates/DISCOVERY-GUIDE.md`) |
| Samples | `docs/discovery/samples/` (forms, spreadsheets, screenshots), if present |
| Rates | `docs/discovery/RATES.md` (the Solution Designer's own day rates, retainer tiers, cloud cost assumptions), if present |
| Output – report | `docs/discovery/DISCOVERY-REPORT.md` ([template](templates/DISCOVERY-REPORT.md)) |
| Output – requirements | `docs/REQUIREMENTS.md`, status **Draft**, in the format of `docs/templates/REQUIREMENTS.md` |
| Output – proposal | `docs/discovery/PROPOSAL.md` ([template](templates/PROPOSAL.md)) |

## Golden Rules

1. **The notes are the only source.** Every statement about the customer's business, process, numbers, rules, users or constraints comes from the notes or samples. Cite the session and the position of the bullet in a comment or the trace column: `S2 · said 3` (third bullet under "What they said"), `S2 · saw 1`, `S2 · open 2`, `S2 · SA1`. If it isn't in the notes, it is a question, not a fact.
2. **Customer words vs. designer observations.** Lines marked `SA:` are the designer's observations, not the customer's statements. Present them as "our observation", never as something the customer said.
3. **Numbers exactly as heard.** Limits, volumes, times and amounts are copied exactly. A vague value ("about", "usually", "quickly") becomes an open question with suggested options, never a chosen number.
4. **No invented prices or effort.** Use only rates and effort figures from `RATES.md`. Without them, write `<<price: SA to fill>>` and `<<person-days: SA to estimate>>`, and list the work items the estimate must cover so the Solution Designer can size it. Cloud running costs: give a range only if `RATES.md` holds cloud assumptions or you looked prices up from an official source in this session; otherwise `<<cloud range: SA to fill>>`. Never present a price as researched unless you looked it up from an official source in this session, with its URL and date.
5. **Always offer a no-new-system option.** Options include at least one of: change the process with existing tools, or buy an off-the-shelf product. Explain honestly when a custom build is not the best choice. A recommendation that always says "build with us" is not credible.
6. **Plain language.** No jargon in the Discovery Report and the proposal: "sign-in with your company account", not "OIDC". Technical terms only in the SRS, and each is explained in its glossary.
7. **Personal data stays out.** Don't copy client names, phone numbers, ID numbers or health details from notes or samples. Use roles and invented examples, marked as examples. If the notes contain personal data, tell the user.
8. **Draft until signed.** The SRS has status `Draft`, version `0.1`, and an empty approval section. The report and proposal say "Draft for review". Never fill a signature, approval date or customer acceptance.
9. **Nothing is sent.** Write the three files only. The Solution Designer reviews, prices and presents them.

## Workflow

### Step 1 — Read and inventory
- Read every note and sample. List: who was in each session (roles), the stated problem, goals and success measures, the current process, pain points with their cost, rules, numbers, users and scale, systems in use, data types (flag personal data), constraints (budget range, deadline, hosting, stack), and who will run the system after go-live.
- Flag contradictions between sessions (two different limits, two process versions) and missing essentials: no decision owner, no success measure, no budget or deadline, no post-go-live owner.

### Step 2 — Problem and value
- Write the problem in the customer's words, with one real example from the notes.
- Quantify its cost only from the notes (hours per week, errors per month, lost sales). If the notes give no figure, say so and add the question; do not estimate it yourself.
- Turn "what success looks like" into 1–3 measurable business objectives (`BO-###`). If a measure is missing, propose one as a question.

### Step 3 — Current process
- Write the process as numbered steps (who → does what → where it's recorded). Mark each step where the notes say it breaks.
- Add a simple Mermaid flowchart of the current process if it has more than five steps or any branching.

### Step 4 — Options
Write 2–3 options. For each: what it is in one sentence, how it solves the pain points (by step number), what it doesn't solve, effort and cost range (per Rule 4), time to working, who runs it afterwards, and risks. Include the no-new-system option (Rule 5). Name a specific off-the-shelf product only if the notes name it or you looked it up in this session; otherwise describe the category and add "check available products for <the key need>" as a next step before the recommendation is final. Then a comparison table and a recommendation with the reason and what would change it.

### Step 5 — Draft SRS
Fill `docs/REQUIREMENTS.md` from the template for the **recommended** option only:
- Actors, functional requirements (`The system shall …`), business rules with exact values and examples, NFRs only where the notes give a target (otherwise listed with a question), data with classification and retention, integrations, constraints, assumptions, out of scope.
- A requirement with any open question carries it in the trace column and the **Open questions** list at the end of the report.
- Priorities (MoSCoW) are proposed by you from the notes and marked "proposed, customer to confirm". Requests the customer mentioned but that are outside the first version get `W` (won't, this release) and appear under Out of scope.
- Status Draft, version 0.1, every requirement row status `Draft`, change log row "Drafted from Discovery sessions S1–Sn".
- Questions: **blocking** = must be answered before the customer can sign the requirements. Mark each question Blocking yes/no and what it is needed before (signing, quoting, building).

### Step 6 — Proposal
Fill the proposal template: scope = the draft SRS's Must and Should requirements, what's excluded, phases, Build price (per Rule 4), Run retainer options, assumptions the price depends on, change-request rule, payment milestones, acceptance (UAT sign-off), warranty period placeholder, and what the customer must provide (decision owner, people's time, test accounts, data samples).

### Step 7 — Self-check
- Every fact traces to a note. Every vague value is a question. No invented price, number, person or date.
- The report reads cleanly for someone with no technical background (spot-check for jargon).
- The no-new-system option is present and honestly assessed.
- No personal data copied.

### Step 8 — Tell the user
Short:
- What was drafted (three files).
- The questions the customer must answer before the SRS can be signed, blocking ones first.
- The placeholders the Solution Designer must fill (prices, warranty, dates).
- Contradictions found between sessions.
- Any personal data found in the notes.
Then: "Review every line before presenting. After the customer signs the SRS, run `/requirements-to-stories`."
