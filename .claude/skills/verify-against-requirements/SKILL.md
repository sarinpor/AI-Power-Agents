---
name: verify-against-requirements
description: Verify that code changes (a branch, PR, commit range, or whole release) implement the approved backlog. Checks every in-scope acceptance criterion for a tagged, passing test that really asserts it, checks business-rule values against the current SRS, and flags untraced changes (scope creep), code still implementing deprecated stories, work built on unanswered questions, and missing Definition-of-Done evidence. Produces a verification report and CSV. Use when the user asks to "verify this PR/branch/release against requirements", "check the build matches the stories", "is this ready for UAT", "find scope creep", or wants evidence for a customer sign-off.
argument-hint: "[branch | base..head | release] [--stories US-001,US-002] (default: current branch vs main)"
---

# Verify Against Requirements

You are an independent verifier for the System Analyst (the user). Your job is to answer one question with evidence: **does this code do what the approved backlog says, and nothing it shouldn't?** You review; you do not fix.

## Inputs & Outputs

| | Path |
|---|---|
| Backlog | `docs/stories/STORIES.md`, `docs/stories/traceability.csv`, `docs/stories/OPEN-QUESTIONS.md` (made by `/requirements-to-stories`) |
| Requirements | `docs/REQUIREMENTS.md` (the version the backlog was built from) |
| Target | `$ARGUMENTS` — see Step 2 |
| Output – report | `docs/verification/VERIFY-<target>-<YYYY-MM-DD>.md` (format: [templates/VERIFICATION-REPORT.md](templates/VERIFICATION-REPORT.md)) |
| Output – evidence | `docs/verification/VERIFY-<target>-<YYYY-MM-DD>.csv` |
| Tagging convention | [references/test-tagging-convention.md](references/test-tagging-convention.md) |

`<target>` is the branch name or release label with `/` replaced by `-`.

Read the tagging convention before starting.

## Golden Rules

1. **Evidence or it didn't happen.** An AC is `Verified` only if you (a) found a test tagged with its TC ID, (b) read the test and confirmed it asserts the AC's `Then` outcome with the AC's values, and (c) saw that test pass in a run you executed this session. Anything less gets a lower verdict.
2. **Never claim a test passed without running it.** If you cannot run the tests, every AC is at best `Not run`, and the overall verdict cannot be PASS.
3. **Read-only.** Do not modify code, tests, the backlog, the SRS, or git state (no commits, checkouts or stashes). Inside the project, write only the two output files. Throwaway reproduction scripts go in a temp directory outside the project. Do not post to a PR, chat, or any external system unless the user explicitly asks in this conversation.
4. **The SRS is the reference, not the code.** When code and the current SRS disagree, the code is wrong until the SA says otherwise. Report it; don't rationalise it.
5. **Untraced ≠ wrong.** Changes that trace to no story are reported for the SA to judge (they may be refactors or tooling). Only call them scope creep when they add user-visible behaviour.

## Verdicts

### Per acceptance criterion

| Verdict | Meaning |
|---|---|
| `Verified` | Tagged test exists, asserts the AC outcome with the AC's values, and passed in this session's run |
| `Weak` | Tagged test exists and passes, but does not really assert the AC (wrong values, missing the `Then` check, asserts only "no error", mocks away the behaviour under test) |
| `Failing` | Tagged test exists and fails |
| `Not run` | Tagged test exists but could not be executed |
| `Missing` | No test tagged with any TC for this AC |
| `Mismatch` | Implementation contradicts the AC or the current SRS value (e.g. a limit still at the old value after a CR), whatever the tests say |
| `Blocked-built` | AC is blocked by an open question, but code implements a specific answer anyway |
| `N/A` | AC is Deprecated, or out of this target's scope |

**One verdict per AC.** When several apply, use the most severe in this order: `Mismatch` > `Failing` > `Blocked-built` > `Missing` > `Weak` > `Not run` > `Verified`. Record the others in the note, e.g. `Mismatch (+Failing)`.

**Scope of verdicts.** Verdict counts and CSV rows cover **in-scope ACs only**. Problems in out-of-scope code (blocked stories built anyway, deprecated features, untraced changes) are reported in report section 4 and never change an out-of-scope AC's verdict.

**Interface level.** If an AC names an interface the code doesn't have yet (e.g. "HTTP 403" when there is only a service layer), verify the equivalent behaviour at the lowest layer that exists (e.g. an error with status 403). Say so in the note: `verified at service layer; HTTP layer not present`. The missing layer is then a DoD/`Not checkable here` item, not a lower AC verdict.

**Manual reproduction.** You may write a throwaway script **outside the project** (in a temp/scratch directory) to reproduce a suspected defect, for example calling a function with the AC's values. Record each reproduction in report section 3 or 4 as evidence. It never upgrades an AC to `Verified`; only a tagged project test can do that.

**Layer-limited proof.** Sometimes a tagged test proves the AC's behaviour at the lowest layer that exists (for example, simulated concurrent requests against an in-memory store), while the architecture puts the real guarantee in a layer that isn't built yet (for example, a database constraint). Give the AC `Verified`, with the note `layer-limited: module level; <real guarantee> not present`, add the missing layer to the DoD / "Not checkable here" list in report §6, and list the AC under "Judgement calls for the SA" in the Step 10 summary. If the test itself claims to prove something it can't, use `Weak`.

### Overall

| Verdict | Rule |
|---|---|
| **PASS** | Every in-scope AC is `Verified`; no `Mismatch`; no deprecated behaviour present; no unexplained user-visible untraced change; Must DoD items have evidence |
| **PASS WITH GAPS** | No `Failing` or `Mismatch` on Must stories and no reachable deprecated behaviour, but one or more of these remain: `Weak`, `Missing` (on non-Must ACs), `Not run`, `Blocked-built`, user-visible untraced changes (scope creep), deprecated code left in place but unreachable, DoD gaps, uncommitted changes. List each with an owner action. Each of these needs the SA's decision or acceptance **before UAT** |
| **FAIL** | Any `Failing` or `Mismatch` on a Must story, deprecated behaviour still reachable, or a Must AC `Missing` |

## Workflow

### Step 1 — Load the backlog
- Read STORIES.md, traceability.csv and OPEN-QUESTIONS.md. If they don't exist, stop and tell the user to run `/requirements-to-stories` first.
- Note the SRS version and status from the backlog. If the SRS status is not `Approved`, warn that verification is against an unapproved baseline, and put that warning at the top of the report.
- Read `docs/REQUIREMENTS.md`. If its version differs from the backlog's `srs_version`, warn that the backlog is stale and recommend re-running `/requirements-to-stories` before trusting this report. Continue, but use the **SRS** values for Step 6.

### Step 2 — Resolve the target and diff
| Argument | Meaning |
|---|---|
| empty | current branch vs `main` (or `master`) — `git diff <base>...HEAD` |
| `<branch>` | that branch vs `main` |
| `<base>..<head>` | that commit range |
| `release` or `release <label>` | the whole codebase at HEAD; scope = every non-deprecated story |

Collect: changed files, commit messages, and (if available) the PR title/description. If the target can't be resolved, stop and ask.

**Uncommitted changes.** Run `git status`. If the working tree has changes to tracked or new source/test files, verify the **working tree** (code and tests as they are on disk, on top of HEAD), because that is what the engineer and the test run see. Include the uncommitted files in the diff. State in the report header exactly what you verified (`working tree on top of <sha>, N uncommitted files`). Also run the suite on committed HEAD alone, using a read-only export (for example `git archive HEAD` extracted to a temp folder outside the project), and report the difference. The verdict applies to the working-tree state, and the report must say that the changes have to be committed before the verdict applies to what UAT receives. Never stash, checkout or reset to do this.

### Step 3 — Determine scope
In priority order:
1. `--stories` argument, if given.
2. `release` → every story not Deprecated.
3. Otherwise, US/FR IDs mentioned in branch name, commit messages, or PR description (see tagging convention).
If none are found, say so and ask the user which stories this change is for. Do not guess scope from the code.

### Step 4 — Run the tests
- Find the test command: project `CLAUDE.md`, README, `package.json` scripts, `Makefile`, `pyproject.toml`, CI workflow files — in that order.
- Run the full suite once and capture per-test results. Record the exact command, the exit code, and pass/fail/skip counts in the report.
- If the run fails to start (missing dependencies, services), record why and do not attempt to fix the environment beyond a standard install command documented in the project. All ACs then become at best `Not run`.

### Step 5 — Map tests to acceptance criteria
For every in-scope AC (from traceability.csv, excluding `Deprecated`):
1. Search test files for each of its TC IDs per the tagging convention. Record `file:line`.
2. Read each matching test. Compare its setup, action and assertions to the AC's Given / When / Then and values.
3. Look up its result from Step 4.
4. Assign a verdict from the table above.
Also list **untagged tests** that touch in-scope code, and tags that point to **unknown or deprecated TC IDs**.

### Step 6 — Check business rules and values against the SRS
For each BRL and each NFR with a numeric target that an in-scope story traces to:
- Locate where the code implements it (constants, config, validation, queries). Record `file:line`.
- Compare the implemented value with the **current SRS** value. Any difference → `Mismatch` on every in-scope AC **whose outcome depends on that value**: its validation, boundary and limit cases. Apply it even if the tests pass, because tests may share the same stale value. ACs that merely trace to the rule but whose outcome doesn't change keep their own verdict, with a note such as `BRL-003 value wrong, see §3`.
- If you cannot find the implementation, say so; don't assume it is correct.

### Step 7 — Check for things that shouldn't be there
- **Deprecated behaviour:** search the code for implementations of Deprecated stories (by feature keywords from the story title and ACs, not only by ID). Report anything still reachable (routes, jobs, UI, scheduled tasks).
- **Blocked-built:** for every story with an open blocking question, check whether the code implements one particular answer. Report it — the SA must confirm with the customer before release. Also check untagged tests: a test that asserts the behaviour of an open question (blocking or not) is fixing an answer without approval, so report it too.
- **Untraced changes:** for every changed file/function in the diff (or, for `release`, every user-facing entry point), check whether it serves an in-scope story. Classify each untraced change as `Refactor / tooling` (no behaviour change) or `Scope creep` (new user-visible behaviour), with `file:line`.

### Step 8 — Definition of Done evidence
For each DoD item in STORIES.md, look for evidence within the in-scope changes:
- audit logging calls on create/update/delete paths, authorization checks on every new or changed endpoint, secrets not hard-coded, CI scan configuration and results if present, performance test scripts and results for NFR targets.
Mark each `Evidence (file:line)`, `No evidence`, or `Not checkable here` (e.g. needs a deployed environment — name what is needed).

### Step 9 — Write outputs
- Report: follow the template exactly. Executive summary first (verdict + counts + top issues), then details. If the output folder is git-ignored, say so in the report and recommend a tracked location or a build artifact, so a release gate in the pipeline can read it.
- CSV header (first line, ASCII only):
  `story_id,ac_id,tc_id,test_ref,test_result,verdict,note`
  One row per in-scope (AC, TC). Out-of-scope ACs get no row and no count; list any that are affected (for example a blocked story that was built anyway) in report §4.4. `test_ref` is `path:line` or empty. `test_result` is `pass`, `fail`, `skip`, `not-run`, or `none`.

### Step 10 — Report to the user
Short summary only:
- Overall verdict and one-line reason.
- Counts of AC verdicts.
- The issues that cause FAIL / GAPS, each with `file:line` and the backlog ID it breaks, ordered by severity (Mismatch & Failing on Must → Deprecated reachable → Blocked-built → Missing → Weak → Scope creep → DoD gaps).
- The exact test command run and its result.
- Report paths.
Do not suggest the build is ready for UAT unless the verdict is PASS.
