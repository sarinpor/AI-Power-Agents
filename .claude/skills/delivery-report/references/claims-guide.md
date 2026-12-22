# Claims Guide — what the evidence lets you say

A customer-facing report is only worth showing if every sentence is true. Pick the strongest wording the evidence supports, and no stronger.

## Evidence ladder

| Level | Evidence | Allowed wording | Forbidden wording |
|---|---|---|---|
| 0 | Nothing, or intent only ("we plan to") | "Planned", "not yet done", "to be decided" | "Done", "implemented", "in place" |
| 1 | A document says so (design, plan, ADR) | "Designed", "specified in <doc>" | "Implemented", "working" |
| 2 | Code or configuration exists (read, not run) | "Implemented in code", "configured" | "Tested", "verified", "works" |
| 3 | An automated test ran and passed in a recorded run | "Tested: <n> tests passed on <date>, commit <sha / working tree>" | "Verified against requirements", "secure" |
| 4 | A verifier read the test, confirmed it asserts the criterion, and saw it pass | "Verified against criterion AC-… (verification report <file>, <date>)" | "Complete", "bug-free" |
| 5 | Exercised in the target environment by a person, with a record (UAT sign-off, restore drill, rollback rehearsal, load test result) | "Demonstrated in <environment> on <date> (<record>)" | "Guaranteed" |

Level 5 evidence needs a record you can point to. Absence of a record means level ≤ 4.

## Words that need a specific source

| Word | Allowed only if |
|---|---|
| secure / safe | **Never** as a bare claim. Write which controls exist (level ≥ 2), which are tested (level ≥ 3), which threats are open. |
| compliant (PDPA, ISO, etc.) | The customer's compliance owner has assessed it and that is on record. Otherwise: "designed to support; not assessed". |
| ready / go-live ready | The release-readiness verdict in the deployment plan is READY. |
| complete / all requirements met | Every in-scope requirement has level-4 evidence **and** no open blocking question. |
| fast / performant | A load test result against the stated target exists (level 5). Otherwise: "target is X; not yet measured". |
| available / reliable / backed up | A stated target and a drill record exist. Otherwise: "assumed; not yet tested". |
| deployed / live / running | It is running in a named environment and you can point to a deployment record. |

## Counting rules

- Always give numerator **and** denominator, and the denominator is the whole scope, not the part that was checked. "2 of 13 stories verified", never "all verified".
- Say what the number covers and its date or commit. Numbers come from a named file. Don't round up, don't average away a failure.
- Separate **built** from **verified** from **deployed**. A feature can be built but not verified, and verified but not deployed.

## Status colours (use text labels as well as colour)

| Label | Meaning |
|---|---|
| ✅ Done and evidenced | Level ≥ 4 (or 5 where the item needs it) |
| 🟡 In progress / partial | Evidence at level 2–3, or part of the scope |
| ⚠️ Needs your decision | Open question or accepted-assumption waiting for the customer or SA |
| ⛔ Blocked / not started | Level 0–1, or blocked by an open question |

## Tone for customers

- Plain language first, ID second: "Cancel a booking (US-003)". Explain every ID prefix once in a glossary.
- Put bad news in the summary, not the appendix. Lead with status, then what it means, then what happens next.
- Every gap has an owner and a next action.
- No marketing adjectives. Numbers and dates.
