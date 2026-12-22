# Test Tagging Convention

Traceability only works if code and tests carry backlog IDs. Put this section in every project's `CLAUDE.md` so the engineer agent follows it from day one.

## Tests

Every automated test that verifies an acceptance criterion includes its **TC ID** in the test name, in square brackets:

```js
// JavaScript / TypeScript (node:test, Jest, Vitest, Mocha, Playwright)
test('[TC-006] rejects a booking longer than 3 hours', () => { ... });
```

```python
# Python (pytest)
def test_tc006_rejects_booking_longer_than_3_hours(): ...
# or
@pytest.mark.tc("TC-006")
def test_rejects_booking_longer_than_3_hours(): ...
```

```java
// Java (JUnit 5)
@Test @DisplayName("[TC-006] rejects a booking longer than 3 hours")
void rejectsLongBooking() { ... }
```

Rules:
- One test may carry several TC IDs (`[TC-006][TC-007]`) if it really asserts each one.
- Use the test data and expected result from the TC row in STORIES.md.
- A test for a TC whose AC is Blocked is marked skipped with the question ID: `test.skip('[TC-018] … (blocked by Q-003)')`.
- Never tag a test with a Deprecated TC ID. Delete or untag tests when their story is deprecated.

## Search patterns the verifier uses

| Pattern | Matches |
|---|---|
| `\[TC-\d{3}\]` | Bracketed tags in test names |
| `tc_?\d{3}` (case-insensitive) | pytest function names |
| `tc\(["']TC-\d{3}["']\)` | pytest markers |

## Commits, branches and PRs

- Branch: `feature/US-014-admin-daily-view`, `fix/US-002-booking-limit`
- Commit message: `US-002: enforce 3-hour booking limit (BRL-001, CR-001)`
- PR description: a line `Stories: US-002, US-003`

Changes with no story ID (tooling, refactors) use the prefix `chore:` or `refactor:`.

## Code (optional but helpful)

Where a business rule is implemented, reference it in a comment next to the constant or check:

```js
const MAX_BOOKING_HOURS = 3; // BRL-001 (SRS v0.4)
```
