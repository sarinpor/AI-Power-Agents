# Engineering Checklist

## A. Security by design (apply to every change)

| Risk | Rule |
|---|---|
| Broken object-level authorization (acting on someone else's record by ID) | Load the record, then check the actor owns it (or holds a role the SRS allows) **before** any change or disclosure. A role check alone is not enough. |
| Broken function-level authorization | Every action checks the actor's role server-side. Deny by default. Never trust a role, user ID or owner supplied in the request. |
| Acting user taken from input | Booker/author/owner comes from the authenticated actor. Reject a request that names a different one. |
| Injection | Parameterised queries / the framework's safe API. No string-built queries or commands. |
| Missing validation | Validate type, range, format and business rules on the server for every input. Reject, don't silently fix. |
| Sensitive data exposure | No personal data, tokens or secrets in logs, errors or URLs. Error messages state the business reason, not internals. |
| Secrets | Never in code, tests, fixtures or config files in the repo. |
| Missing audit | Where the DoD/NFR requires audit, write the entry **in the same transaction** as the change, with user, timestamp and before/after. Include failed and system actions if the SRS says so. |
| Race conditions | State the concurrency guarantee. If the real guarantee lives in another layer (for example a database constraint), say so and test what is testable here. |
| Error handling | Fail closed. Never swallow an exception that hides a failed security or audit step. |

## B. Code

- [ ] Each business rule is in one place, named after its ID, with its value in a named constant or setting.
- [ ] No magic numbers. No copy-pasted rule values in more than one file.
- [ ] Assumptions (`⚠ Assumed Q-###`) are isolated and commented with the Q-ID.
- [ ] Functions do one thing; names say what the business does, not how.
- [ ] No dead code, commented-out code, TODOs without a Q-ID or story ID, or debug output.
- [ ] No change to files unrelated to the story (check the diff).
- [ ] Time comes from an injected clock/`now` parameter, never read directly inside the rule.
- [ ] Existing style and structure of the project are followed.

## C. Test quality

- [ ] Every AC has at least one test; the name carries the TC ID: `[TC-###]`.
- [ ] Test data is the AC's data (concrete values, boundary values on **both** sides of each limit).
- [ ] Every `Then` and `And` is asserted: the outcome, the error message or code (as the AC states it), the unchanged state after a rejection, and side effects (audit entry, search result).
- [ ] Negative and authorization ACs assert the state afterwards (nothing created, nothing changed).
- [ ] Tests would fail if the rule value were wrong: check a boundary test fails when the constant is off by one step.
- [ ] Deterministic: no real clock, no sleeps, no shared state between tests.
- [ ] A test that proves only part of the AC (a different layer) says so in its name or comment, and the report names what remains.
- [ ] Blocked ACs: skipped with `(blocked by Q-###)`, never deleted. Deprecated TCs: never tagged.

## D. Definition-of-Done mapping

For each DoD line: **Implemented + tested here** (file:line, TC) · **Deferred** (owner story/role, why) · **Not applicable** (why). Never leave a DoD line unmentioned.

## E. Final gate

- [ ] Whole test suite run after the last change; result recorded; nothing that passed before fails now.
- [ ] Every in-scope AC has a passing, tagged test that asserts its full Then.
- [ ] No Blocked AC implemented; no open question answered in code without a marked assumption.
- [ ] No Deprecated behaviour added; none touched without instruction.
- [ ] All business values equal the current SRS.
- [ ] Diff contains only changes traceable to the stories/findings.
- [ ] No secrets, no new dependencies without permission.
- [ ] Report written; every changed test explained; nothing committed or pushed.
