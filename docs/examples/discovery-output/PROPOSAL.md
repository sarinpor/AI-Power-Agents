> **Draft for review**

<!-- Drafted 2026-12-22 by /discovery. No RATES.md found: every price is a placeholder for the Solution Designer. -->

# Proposal — <<customer name: SA to fill>> (tutoring centre) — Fees and Make-up Credits System

| | |
|---|---|
| Based on | Discovery Report v0.1 and draft requirements v0.1 |
| Valid until | <<date: SA to fill>> |
| Prepared by | <<Solution Designer: SA to fill>> |

## 1. What we will deliver

A simple web system for the owner, the two branch admins and the tutors. It keeps one list of students and classes for both branches, sends each parent the monthly fee with a PromptPay QR code on LINE, marks fees paid automatically when the payment arrives, reminds parents before the due date, and keeps make-up credits that can be used at either branch and expire on time. Parents keep using LINE and do not install anything. Tutors see only their own classes; admins see their own branch; the owner sees both.

**Included** (from the requirements):
| Requirement | In plain words | Priority |
|---|---|---|
| FR-001 | Enter each student once, with branch and parent contact | Must |
| FR-002 | Set up classes with tutor, schedule and maximum size | Must |
| FR-003 | Enrol a student; refuse when the class is full | Must |
| FR-004 | Create each student's monthly fee per course | Must |
| FR-005 | Apply the 10% sibling discount to the second child | Must |
| FR-006 | Send each parent the fee and a PromptPay QR on LINE on the 25th | Must |
| FR-007 | Mark a fee paid automatically when the payment arrives | Must |
| FR-008 | List payments that could not be matched, for the admin to match | Should |
| FR-009 | Show unpaid fees: own branch for admins, both branches for the owner | Must |
| FR-010 | Remind parents on LINE before the due date | Should |
| FR-011 | Remind parents on LINE when a fee is late (rule to agree) | Should |
| FR-012 | Record when a parent tells you about an absence | Must |
| FR-013 | Give a make-up credit only if told at least 24 hours before the class | Must |
| FR-014 | Expire unused make-up credits 30 days after the missed class | Must |
| FR-015 | Book a make-up into a class with a free seat at either branch | Must |
| FR-016 | Show each student's open make-up credits and expiry dates | Must |
| FR-017 | Tutors record attendance for their own classes | Should |
| FR-018 | Each person sees only what their role allows | Must |
| FR-019 | Move current students, unpaid fees and make-up credits from Excel and the notebooks | Should |

**Not included:** AI chatbot for parents on LINE; mobile app for parents; tutor payroll; parents enrolling themselves; refund recording (a "Could" item, can be added later as a change); payments made other than by PromptPay transfer.

## 2. How we work

1. You approve the requirements. They become the scope of this proposal.
2. We build in short rounds and show you the result each round.
3. Every part is tested against what you approved, and you get a report showing how it was checked.
4. You test it yourself (user acceptance test) before it goes live.
5. A person you name approves the go-live.
6. We run and support it on a monthly plan.

AI tools help us design, build and test. A named person reviews everything and is accountable to you. Your data and credentials are handled as agreed in section 7.

## 3. Timeline
The system must be working before the new term starts in May 2027 (exact date to confirm, Q-018). Durations below are for the Solution Designer to fill.

| Phase | What happens | Duration | Your part |
|---|---|---|---|
| Requirements sign-off | You answer the blocking questions and sign the requirements | <<SA to fill>> | Owner answers questions, signs |
| Build round 1 | Students, classes, enrolment, sign-in and who-sees-what (FR-001–003, FR-018, FR-019) | <<SA to fill>> | Review demo; provide cleaned Excel data |
| Build round 2 | Monthly fees, sibling discount, LINE fee messages with PromptPay QR, automatic matching, reminders (FR-004–011) | <<SA to fill>> | Review demo; set up payment service and LINE access with us |
| Build round 3 | Make-up credits and attendance (FR-012–017) | <<SA to fill>> | Review demo |
| UAT | You test in a test environment | <<SA to fill>> | Admins and owner test, sign-off |
| Go-live | Switch from Excel and notebooks before the new term | <<date: SA to fill, before May 2027>> | Named approver |

## 4. Price

| Item | Price | Basis |
|---|---|---|
| Build (fixed price for the scope in section 1) | <<price: SA to fill>> | <<person-days: SA to estimate>>; assumptions in section 8. Your stated budget for the first version: around 150,000 to 250,000 baht. |
| Discovery credit | <<amount or "none": SA to fill>> | |
| Cloud running cost (paid to the provider) | <<range per month, estimate: SA to fill>> | Small system: 2 branches, about 300 students, 11 staff users. Estimate only. |
| Other running costs (paid to the provider) | <<to confirm>> | Payment service fees per payment, if used (Q-009); LINE message costs depending on your plan (Q-022) |

**Payment milestones:** <<SA to fill, e.g. at signing / at UAT start / at go-live>>. You told us you would prefer to pay monthly rather than a big up-front amount (S4). Whether the build can be paid monthly is open (Q-017): <<SA to decide whether to offer a monthly build option>>.

## 5. Run and support (monthly)

| Plan | Includes | Response time | Price per month |
|---|---|---|---|
| Basic | Hosting management, monitoring, backups, security updates | <<SA to fill>> | <<price: SA to fill>> |
| Standard | Basic + <<n>> hours of changes per month | <<SA to fill>> | <<price: SA to fill>> |

Minimum term: <<months: SA to fill>>. Notice period: <<days: SA to fill>>.

Who looks after the system after go-live is not yet decided on your side (Q-007).

## 6. Changes

Anything not in section 1 is a change. We describe it, its price and its effect on the timeline, and do it only after you approve it in writing.

## 7. What we need from you
- A decision owner (the Owner) who answers questions within <<n>> working days.
- Time from both admins and a tutor, for questions and testing.
- Test accounts and sample data with personal data removed.
- Access to set up your LINE Official Accounts for automatic messages, and a decision on the bank or payment service for PromptPay (Q-009).
- A named person responsible for personal data, and a way to collect parents' consent (Q-006).
- Decisions on the blocking questions in the Discovery Report (class size, fee rules per branch, late payment, due date, record keeping).
- An agreement on what data may be used with AI tools (default: none of your customers' personal data).

## 8. Assumptions this price depends on
- Users: 1 owner, 2 admins, 8 tutors; about 300 students at 2 branches (Q-019 for growth).
- Parents use LINE only and do not sign in to the system (Q-020).
- One LINE Official Account per branch; you provide access.
- PromptPay payments can be confirmed automatically through your bank or a payment service you agree to use (Q-009). If not, automatic matching (FR-007) is replaced by manual matching and the price changes.
- Same fee rules at both branches (Q-002). If not, effort increases.
- Class size, late-payment rule, due date, make-up day counting and record-keeping period are decided before building starts (Q-001, Q-003, Q-004, Q-005, Q-010).
- Attendance by tutors (FR-017) and data import (FR-019) are included; removing them lowers the price (Q-015, Q-016).
- Hosting: our choice, safe and low-cost, as you asked (S4).
- No chatbot, parent app or payroll.

## 9. Acceptance and warranty
- Accepted when you sign the user acceptance test.
- Warranty: defects against the approved requirements fixed free for <<period: SA to fill>> after go-live.

## 10. Acceptance of this proposal
| Role | Name | Signature | Date |
|---|---|---|---|
| Customer | | | |
| <<Agency: SA to fill>> | | | |
