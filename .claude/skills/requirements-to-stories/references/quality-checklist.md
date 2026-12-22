# Quality Checklist — Requirements → Stories

## A. Ambiguity triggers (raise a question when found)

| Trigger | Examples | Ask for |
|---|---|---|
| Vague quality words | fast, quick, easy, user-friendly, intuitive, simple, modern, flexible, robust, secure, scalable, efficient, appropriate, adequate | A measurable target (time, %, count, standard) |
| Open-ended lists | etc., and so on, such as, including but not limited to | The complete list |
| Unbounded quantifiers | all, any, every, always, never (without scope) | Exact scope and exceptions |
| Weak modals | should, may, might, could, possibly (in an FR statement) | Is it Must or optional? Which MoSCoW? |
| Undefined actor | "the user", "they", passive voice ("is approved") | Which ACT-### performs it? |
| Undefined term | Business term not in the Glossary | Definition |
| Missing boundaries | Limits, min/max, date ranges, time zones, currency, rounding | Exact values and edge behaviour |
| Missing failure behaviour | Integration or step with no error/timeout handling described | What should happen on failure? |
| Conflicts | Two FRs/BRLs that cannot both be true | Which one wins? |
| Compound requirement | One ID containing "and"/"or" with separate behaviours | Approve a split into separate IDs |
| Missing NFR attributes | NFR without target or verification method | Target + how it will be measured |
| Data with no classification | Entity holding personal data without classification/retention | Classification, retention, legal basis |
| Concurrency | Two users acting on the same record or slot at once (double booking, simultaneous edits, duplicate submissions) | Expected behaviour: first wins, locking, or idempotency |
| Missing common NFR categories | No availability, backup/recovery (RPO/RTO), encryption, or maintainability NFR at all | Confirm whether they apply; raise as non-blocking, never invent |

## B. Story quality (INVEST)

- **I**ndependent — can be built and demoed without waiting on another story (or the dependency is stated).
- **N**egotiable — describes the need, not the UI implementation.
- **V**aluable — the "so that" names a real benefit; link a BO-### where possible.
- **E**stimable — enough detail to size; otherwise raise a question.
- **S**mall — fits in one sprint. Size L → consider splitting.
- **T**estable — has ACs that are pass/fail.

### Splitting patterns (use when a story is L or covers several behaviours)
1. By workflow step (create / edit / cancel).
2. By business rule variation (standard vs. exception case).
3. By actor (employee vs. admin).
4. By data variation (single vs. bulk, one channel vs. another).
5. Happy path first, then edge cases as follow-up stories.
6. By integration (manual first, then automated sync).

## C. Acceptance criteria quality

- [ ] Uses Given / When / Then with one action in `When`.
- [ ] Uses concrete example data (not "a valid date" — use "2026-12-15 09:00").
- [ ] Outcome is observable (message text, status, record created, HTTP code, email sent).
- [ ] No vague words from section A.
- [ ] Covers happy path, each validation rule, each BRL, and authorization where relevant.
- [ ] Does not prescribe implementation (no table names, frameworks) unless it is a stated constraint (CON-###).

## D. Coverage

- [ ] Every FR → ≥1 story → ≥1 AC → ≥1 TC.
- [ ] Every BRL → ≥1 AC (positive and negative).
- [ ] Every Must NFR → Definition of Done item or specific AC, and ≥1 TC.
- [ ] Every INT → ACs for success, failure and timeout.
- [ ] Every DATA entity with PII → AC or DoD item for access control and retention.
- [ ] No story traces only to an assumption.
- [ ] No orphan IDs (story without source, TC without AC).

## E. Final gate before reporting "Ready"

- [ ] Zero blocking open questions on Must items.
- [ ] Zero uncovered source IDs (or each explained).
- [ ] SRS status is Approved (otherwise outputs marked DRAFT).
- [ ] Existing IDs preserved if re-running.
