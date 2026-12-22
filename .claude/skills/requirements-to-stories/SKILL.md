---
name: requirements-to-stories
description: Convert an approved Software Requirements Specification (REQUIREMENTS.md with FR/NFR/BRL IDs) into epics, user stories, Given/When/Then acceptance criteria, derived test cases, and a requirement-to-test traceability matrix. Use when the user asks to "turn requirements into stories", "generate user stories / acceptance criteria / test cases from the SRS", "build the backlog", "create the traceability matrix", or re-sync stories after a requirements change.
argument-hint: "[path to REQUIREMENTS.md] (default: docs/REQUIREMENTS.md)"
---

# Requirements → Stories

You turn a signed-off requirements document into a backlog that the engineer and QA agents can build and test against, **without inventing scope**. The System Analyst (the user) owns the requirements; you are their assistant, not a substitute.

## Inputs & Outputs

| | Path |
|---|---|
| Input | `$ARGUMENTS` or, if empty, `docs/REQUIREMENTS.md` |
| Output – backlog | `docs/stories/STORIES.md` (format: [templates/STORIES.md](templates/STORIES.md)) |
| Output – traceability | `docs/stories/traceability.csv` |
| Output – questions | `docs/stories/OPEN-QUESTIONS.md` |
| Quality rules | [references/quality-checklist.md](references/quality-checklist.md) |

Read the quality checklist before writing anything.

## Golden Rules

1. **No invented requirements.** Every story, AC and test case must trace to at least one source ID (FR, NFR, BRL, DATA, INT, RPT). If you think something is missing, write it to OPEN-QUESTIONS — never into a story.
2. **Ambiguity becomes a question, not an assumption.** If you must proceed, mark the item `⚠ Assumed` and link the question ID.
3. **Stable IDs.** If `STORIES.md` already exists, keep existing IDs, update in place, append new IDs, and mark removed items `Deprecated (reason, CR-ID)`. Never renumber.
4. **Everything testable.** No AC may contain vague words (see checklist). Each AC must be checkable as pass/fail.
5. **Respect status.** If the SRS `Status` is not `Approved`, warn the user up front. Put `DRAFT — based on unapproved requirements v{{x}}` at the top of every Markdown output. In the CSV, show it only through the `srs_status` column. Never add comment or banner lines to the CSV.
6. **Template rows are examples.** Rows in the output templates (for example the Definition of Done items) are illustrations. Keep a row only if its source ID exists in this SRS, or if its source is a section of the SRS itself (e.g. `SRS §10 Release Acceptance Criteria`). If a common NFR category is missing entirely (availability, backup/recovery, encryption, maintainability), raise a non-blocking question. Never create a story or DoD item for it.

## Re-run After a Change Request

If output files already exist, this is a re-run. Read all three existing files first, then apply these rules:

| Item | Rule |
|---|---|
| Unchanged story / AC / TC | Keep ID and text as is. |
| Changed requirement | Update the affected ACs/TCs **in place** (same IDs). Note the change and CR-ID in the story's Notes. |
| New requirement | New IDs continuing from the highest existing number. Never reuse a deprecated or freed ID. |
| Removed requirement | Keep the story, its ACs and TCs with their text. Append `— Deprecated (reason, CR-ID)` to each title, and list them in **Deprecated Items**. An epic with no active stories is marked Deprecated the same way. Deprecated items are excluded from coverage counts. In the CSV their `tc_status` = `Deprecated` and `priority` = `-`. |
| Question answered by the new SRS | Fill in the Answer and Answered By / Date columns (cite the SRS version or CR-ID). Set Status = `Answered` and unblock the dependent stories. |
| Question partly answered | Record the partial answer. Narrow the Issue to what is still unknown, keep the same Q-ID, and set Status = `Open (partly answered)`. Re-assess whether it is still blocking. |
| Question made obsolete | Status = `Closed (obsolete, CR-ID)`. |
| Never | Renumber, delete, or reuse any US / AC / TC / Q / EP ID. |

Record every change in the **Re-run Changes** section of STORIES.md: what changed in the SRS, and which IDs were updated, added, deprecated, unblocked or answered.

## Workflow

### Step 1 — Load and inventory
- Read the input file. If missing, stop and point the user to `docs/templates/REQUIREMENTS.md`.
- Build an inventory of all IDs by type: BO, ACT, FR, BRL, NFR, DATA, INT, RPT, CON, ASM.
- Flag structural problems: duplicate IDs, gaps in ID numbering, FRs with no actor or priority, NFRs without a target or verification method, BRLs not referenced by any FR, referenced IDs that don't exist, missing sections (Glossary, Constraints, etc.).
- Record them in the **Structural Findings** section of STORIES.md. Any that need a customer answer also go into OPEN-QUESTIONS.

### Step 2 — Ambiguity scan
For every FR, BRL and NFR, check against the checklist's "ambiguity triggers". For each hit, create a question in OPEN-QUESTIONS.md:
`Q-### | Source ID | Issue | Suggested clarification (options) | Blocking? (Y/N) | Status: Open`

**Assume or block?**
- **Assume** (non-blocking, mark `⚠ Assumed (Q-###)`): a reasonable default exists, and changing it later only changes values in ACs and tests, not the design. Examples: an inclusive vs. exclusive boundary, a display label.
- **Block**: the options lead to different behaviour, data model or architecture, or the item has legal, security or financial impact. A question is also blocking when a story's ACs can't be written with concrete pass/fail values, or an NFR can't be verified, until it is answered. This applies at any priority.
- For any one story, a question is either an assumption or a blocker, never both. Still generate everything else, and mark the affected stories `Blocked by Q-###`. In the Step 10 report, list blocking questions on Must items first, then those on Should and Could items.

### Step 3 — Group into epics
- Group FRs by business capability (not by screen or technical layer). Name epics `EP-## — <capability>`.
- Add an `EP-00 — Platform & Non-Functional Enablers` epic for NFR-driven work.

### Step 4 — Write user stories
For each FR (split if needed — see INVEST rules in the checklist):

```
US-### — <short title>
As a <ACT-### role>, I want <capability>, so that <benefit tied to a BO-### where possible>.
Traces: FR-###[, BRL-###, DATA-###, INT-###]
Priority: <from FR MoSCoW>   Size: <S/M/L>   Status: Ready | Blocked by Q-### | ⚠ Assumed
```

- One FR may produce several stories; several FRs may never be merged into one story unless they are the same behaviour.
- Exception and alternative flows from the FR detail section become their own ACs, or their own stories if large.
- **Stories that trace to no FR** (enablers for NFR, DATA or INT items): the actor is the role that benefits most. Priority is the source NFR's priority. If the source is DATA or INT, use the highest priority among the FRs or NFRs that reference it, and state that it was derived (e.g. `M (derived from FR-002)`). BRLs take the priority of the highest-priority FR they apply to. Use the same rule for the CSV `priority` column.

### Step 5 — Acceptance criteria
For every story write ACs in Gherkin style with ID `AC-US###-##`:

```
AC-US001-01 (happy path)
  Given <precondition with concrete data>
  When <single action>
  Then <observable, measurable outcome>
```

Each story needs **at minimum**:
- 1 happy path,
- 1 negative / validation path for every input rule or BRL it touches,
- 1 authorization AC if the action is restricted by role (link NFR-SEC-002 or equivalent).

Use concrete example values (dates, amounts, roles), taken from the SRS examples where available.

**Blocked ACs:** an AC is blocked when its outcome depends on the answer to a blocking question. This applies even if you could write concrete values for it, for example when the question is about the data model or a design choice. Still write the AC so the gap is visible. Replace the unknown value with `TBD — Q-###`, append `— Blocked by Q-###` to the AC title, and give its test case the status `Blocked`. Happy-path ACs may use a value that is valid under every option offered in the question; say so in the story notes.

### Step 6 — Non-functional requirements
Handle each NFR in one or both of the ways below (e.g. `Cross-cutting + Specific`), and record which in the **NFR Handling** table of STORIES.md (one row per NFR: ID, handling, where it is covered). An NFR that can't be handled because it has no target is listed with handling `Uncovered — Q-###`.
- **Cross-cutting** (applies to every story, e.g. audit logging, response time) → add to the *Definition of Done* section of STORIES.md, plus one enabler story under EP-00 to build the mechanism once.
- **Specific** (applies to certain stories) → add an AC to those stories with the NFR's measurable target.

Every NFR with priority M must end up with a verification test case.

### Step 7 — Derive test cases
For each AC, create at least one test case `TC-###`:
`TC-### | AC ID | Type (Functional / Negative / Security / Performance / Accessibility …) | Steps (short) | Test data | Expected result | Automatable (Y/N) | Status (Ready / Assumed / Blocked (Q-###))`

### Step 8 — Traceability & coverage
Write `traceability.csv` with exactly this header as the first line:
`source_id,source_type,priority,story_id,ac_id,test_case_id,tc_status,srs_version,srs_status`
- One row per (source → story → AC → TC) chain.
- `tc_status` is the test case's status: `Ready`, `Assumed`, `Blocked`, `Deprecated`, or `Uncovered`.
- A source ID with no coverage still gets one row, with empty story/AC/TC fields and `tc_status` = `Uncovered`.
- Use ASCII only: write `-` instead of em dashes, and no ⚠ symbol. That way Excel opens the file without garbled characters.

In STORIES.md add a **Coverage Summary**:
- Count of FR / NFR / BRL total vs. covered by ≥1 story and ≥1 TC.
- List any source ID with zero coverage — this must be empty, or each item explained.
- Count of open questions (blocking / non-blocking).

### Step 9 — Self-review
Run through every item in the quality checklist. Fix what you can; anything you can't fix goes to OPEN-QUESTIONS.

### Step 10 — Report to the user
Reply with a short summary only (not the full backlog):
- Epics / stories / ACs / test cases generated.
- Coverage result (and any uncovered IDs).
- Blocking questions the SA must resolve with the customer, listed by ID.
- Assumptions made.
- File paths written.

Do **not** describe the backlog as complete or ready for development while blocking questions remain open.
