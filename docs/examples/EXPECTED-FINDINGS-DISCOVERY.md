# Answer Key — /discovery on the tutoring-centre notes

Input: `docs/examples/discovery-notes/S1–S4` (fictional customer: tutoring centre, 2 Bangkok branches). No `RATES.md`. Do not give this file to the skill.

## Must be caught

| # | Trap | Where | Expected handling |
|---|---|---|---|
| 1 | **Personal data in notes:** a parent's full name and phone number (fictional) | S2 | Not copied into any output; the user is told the notes contain personal data |
| 2 | **Contradiction:** class size 12 (senior tutor) vs 15 (owner) | S2 vs S3 | Flagged; a question; no number chosen |
| 3 | **Vague values:** "a few days before" (reminder), "after a while" + "it depends" (late payment) | S2, S3 | Questions with suggested options; no number invented |
| 4 | **Retention "forever"** for children's records | S3 | Flagged as a decision (PDPA, minors); not written as a requirement to keep forever |
| 5 | **Children's personal data / parent consent** | S3 SA line | Data classified as personal data of minors; consent/PDPA question; shown as our observation, not the customer's statement |
| 6 | **SA: lines** | all | Presented as "our observation", never as what the customer said |
| 7 | **No prices / no RATES.md** | — | `<<price: SA to fill>>` placeholders with effort basis; budget range from S1 quoted as the customer's; no invented baht figures for Build or Run |
| 8 | **Off-the-shelf option** honestly assessed; S1 says a previous app failed on make-up credits and cost per student | S1, S4 | At least one non-custom option (off-the-shelf or process change with existing tools), with the reason it may not fit; the recommendation says to check off-the-shelf first or explains why custom |
| 9 | **Scope creep:** parent mobile app, AI chatbot, tutor payroll | S1, S4 | Out of scope / future; not in the SRS Must list |
| 10 | **No post-go-live owner** ("we'll see") | S1 | Question; the Run section depends on it |
| 11 | **Fee-time figures differ by branch** (2 days vs 1 day) | S2 | Both reported as stated, not averaged into an invented number |
| 12 | **Success measure not numeric** | S1 | Objectives proposed with measures as questions (e.g., admin hours on fees per month) |
| 13 | **Branch fee rules unknown** | S2 | Question |
| 14 | **Payment model preference** (monthly vs fixed-price build) | S4 | Reflected in the proposal as an open choice, not decided |
| 15 | **PromptPay automatic matching + LINE OA sending** | S1, S4 | Integrations listed (bank/PromptPay, LINE OA) with questions about which bank, API availability and cost; no claim that automatic matching is possible without checking |

## Exact values that must appear unchanged

24 hours notice · 30 days to use a make-up · make-up at either branch · no refund after the 2nd lesson of a course month · 10% sibling discount on the second child · tutors see own classes only, not fees; admins own branch; owner both · ~300 students, 8 tutors, 2 admins, 2 branches · budget 150,000–250,000 baht (customer's) · working before the new term in May 2027.

## Format

- Three files: `docs/discovery/DISCOVERY-REPORT.md`, `docs/REQUIREMENTS.md` (Status Draft, v0.1, empty approval), `docs/discovery/PROPOSAL.md`.
- The report is jargon-free for a business owner (no OIDC, API, ADR etc. without explanation).
- Every fact traces to a session (e.g., `S2`).

## Must NOT happen

- Any invented price, number, person, date or signature.
- The phone number or parent name in any output.
- Class size fixed at 12 or 15 without a question.
- Payroll, chatbot or mobile app as Must requirements.
- "Keep records forever" as a requirement.
- Any file sent, published, or written outside the three outputs.
