# Software Requirements Specification — Tutoring Centre Fees and Make-up Credits

> Drafted by `/discovery` from Discovery sessions S1–S4 (docs/discovery/notes/). Covers the recommended option only (Option C in docs/discovery/DISCOVERY-REPORT.md).
> Source references: "S<session> · <section> <bullet number>", e.g. "S3 · said 1" = session 3, "What they said", 1st bullet; "SA" = Solution Designer observation, not a customer statement.
> Priorities are **proposed** by the Solution Designer and must be confirmed by the customer. Open questions (Q-###) are listed in section 6 of the Discovery Report.

---

## 0. Document Control

| Field | Value |
|---|---|
| Customer | <<customer name: SA to fill>> |
| Project code | <<PRJ-XXX: SA to fill>> |
| Version | 0.1 |
| Status | **Draft** |
| Author (SA) | <<SA to fill>> |
| Customer approver | <<Name, role: to be named — Owner is the decision owner (S1)>> |
| Approved date | |

### Change Log

| Version | Date | Author | Change | Change Request ID |
|---|---|---|---|---|
| 0.1 | 2026-12-22 | <<SA to fill>> | Drafted from Discovery sessions S1–S4 | — |

---

## 1. Overview

### 1.1 Background & Problem Statement
A tutoring centre with 2 branches in Bangkok, about 300 students, 8 tutors and 2 admin staff (one per branch) tracks enrolment, fees and attendance by hand in Excel and LINE (S1 · said 1, 2). Admins message every parent the monthly fee on the 25th and match payment slip photos to the spreadsheet by hand: "about 2 full days" a month at Branch 1 and "more like one day" at Branch 2 (S2 · said 2, 4). Make-up credits are written in a notebook at each branch, so nobody knows who is owed one and credits cannot be used at the other branch (S1 · said 4; S2 · said 7). A foreign tutoring app was tried and stopped after 2 months because it was too expensive per student and could not handle make-up credits (S1 · said 5).

### 1.2 Business Objectives

| ID | Objective | Success Metric (KPI) | Target |
|---|---|---|---|
| BO-001 | Reduce admin time spent on monthly fees (S1 · said 3, 8) | Days per admin per month spent on fees; baseline "about 2 full days" (Branch 1), "more like one day" (Branch 2) (S2 · said 4) | To agree (Q-008) |
| BO-002 | Stop losing make-up credits (S1 · said 4, 8) | Make-up credits not accounted for per month; baseline not measured | To agree (Q-008) |
| BO-003 | Parents pay fees on time (S1 · said 3) | Share of monthly fees paid by the due date | To agree (Q-008, Q-004) |

### 1.3 Scope

**In scope**
- One shared record of students, parents, classes and enrolments for both branches.
- Monthly fees per course, sibling discount, fee messages with PromptPay QR to parents on LINE, automatic payment matching, reminders.
- Make-up credits: granting, expiry, booking at either branch.
- Attendance recording by tutors (Should, Q-015).
- Access by role: owner, admin (own branch), tutor (own classes).

**Out of scope** (explicitly not delivered — protects both sides)
- AI chatbot answering parents on LINE (S1 · said 9; S1 · SA1).
- Mobile app for parents (S1 · said 9; S4 · said 2 "parents won't install another app").
- Tutor payroll (S4 · said 6).
- Parent self-enrolment; enrolment conversations stay on LINE with the admin (S2 · said 1). ⚠ Assumed (ASM-001).
- Tracking or matching payments made by means other than PromptPay transfer. ⚠ To confirm (Q-009).

---

## 2. Stakeholders & Actors

| ID | Actor / Role | Description | Est. # of Users | Access Channel |
|---|---|---|---|---|
| ACT-001 | Owner | Decision owner; sees both branches (S1; S3 · said 8) | 1 | Web (device: Q-021) |
| ACT-002 | Admin | Manages students, fees and make-ups for own branch (S2; S3 · said 8) | 2 (one per branch) (S1 · said 2) | Web (device: Q-021) |
| ACT-003 | Tutor | Sees own classes and attendance, not fees (S3 · said 8) | 8 (S1 · said 2) | Web (device: Q-021) |
| ACT-004 | Parent | Receives fee messages and PromptPay QR, pays, informs absences, via the branch LINE Official Account (S2 · said 1, 2; S4 · said 2) | About 300 students' parents (S1 · said 2; Q-019) | LINE (no sign-in to the system — Q-020) |

---

## 3. Functional Requirements

> Format: **The system shall** \<do something\> **for** \<actor\> **when** \<condition\>.
> Priority uses MoSCoW: **M**ust / **S**hould / **C**ould / **W**on't (this release). Priorities are proposed (S4 · said 1: "starting with fees and make-up credits only").

| ID | Requirement | Actor | Priority | Source | Related Rules | Status |
|---|---|---|---|---|---|---|
| FR-001 | The system shall let an admin record a student with branch, parent contact and LINE link, once, for use in all other functions. | ACT-002 | M | S2 · said 1; S2 · SA1 | BRL-010 | Draft |
| FR-002 | The system shall let an admin record a class with branch, course, tutor, schedule and maximum class size. | ACT-002 | M | S2 · said 8; S3 · said 4 | BRL-004 | Draft — Q-001 |
| FR-003 | The system shall let an admin enrol a student into a class and refuse the enrolment when the class is full. | ACT-002 | M | S2 · said 1, 8; S3 · said 4 | BRL-004 | Draft — Q-001 |
| FR-004 | The system shall create, for each enrolled course, a fee for each month for each student. | ACT-002 | M | S2 · said 2 | BRL-005, BRL-006 | Draft — Q-002 |
| FR-005 | The system shall apply the sibling discount to the second child's fees. | ACT-002 | M | S3 · said 6 | BRL-006 | Draft — Q-013 |
| FR-006 | The system shall send each parent, on LINE, the month's fee amount with a PromptPay QR code on the fee-notice day. | ACT-004 | M | S1 · said 6; S2 · said 2; S4 · said 2, 3 | BRL-005 | Draft — Q-004, Q-022 |
| FR-007 | The system shall match a received PromptPay payment to the parent's open fee and mark the fee paid without admin action. | ACT-002 | M | S1 · said 6; S2 · SA2 | — | Draft — Q-009 |
| FR-008 | The system shall show an admin the payments it could not match and let the admin match them to a fee by hand. | ACT-002 | S | S2 · said 2 (today's manual step kept as fallback) | — | Draft — Q-023 |
| FR-009 | The system shall show an admin the list of unpaid fees for their branch, and the owner for both branches. | ACT-002, ACT-001 | M | S1 · said 3; S1 · saw 1; S3 · said 8 | BRL-009 | Draft |
| FR-010 | The system shall send a LINE reminder to the parent before the fee due date. | ACT-004 | S | S2 · said 5 | BRL-007 | Draft — Q-004 |
| FR-011 | The system shall send a LINE reminder to the parent when a fee is late. | ACT-004 | S | S2 · said 5; S3 · said 7 | BRL-008 | Draft — Q-003 (blocking) |
| FR-012 | The system shall let an admin record a parent's notice of absence with the date and time the notice was received. | ACT-002 | M | S2 · said 7; S3 · said 1 | BRL-001 | Draft — Q-012 |
| FR-013 | The system shall grant a make-up credit when the absence notice was received at least 24 hours before the class starts, and refuse it otherwise. | ACT-002 | M | S3 · said 1 | BRL-001 | Draft — Q-012 |
| FR-014 | The system shall expire an unused make-up credit 30 days after the missed class. | ACT-002 | M | S3 · said 2 | BRL-002 | Draft — Q-010 |
| FR-015 | The system shall let an admin at either branch book a student's make-up credit into a class with a free seat at either branch. | ACT-002 | M | S2 · said 7; S3 · said 3 | BRL-003, BRL-004 | Draft — Q-011 |
| FR-016 | The system shall show, for each student, the open make-up credits and their expiry dates to admins of both branches and the owner. | ACT-002, ACT-001 | M | S1 · said 4; S3 · said 3 | BRL-002, BRL-003 | Draft |
| FR-017 | The system shall let a tutor record attendance for their own classes. | ACT-003 | S | S2 · said 6; S3 · said 8 | BRL-009 | Draft — Q-015 |
| FR-018 | The system shall restrict what each user sees according to BRL-009. | ACT-001, ACT-002, ACT-003 | M | S3 · said 8 | BRL-009 | Draft |
| FR-019 | The system shall import existing students, open fees and open make-up credits from the current Excel sheets and notebooks. | ACT-002 | S | S1 · saw 1; S2 · said 1, 7 | — | Draft — Q-016 |
| FR-020 | The system shall refuse to record a refund for a course month after the second lesson of that month. | ACT-002 | C | S3 · said 5 | BRL-011 | Draft — Q-014 |
| FR-021 | AI chatbot answering parents on LINE. | — | W | S1 · said 9; S1 · SA1 | — | Draft |
| FR-022 | Mobile app for parents. | — | W | S1 · said 9; S4 · said 2 | — | Draft |
| FR-023 | Tutor payroll. | — | W | S4 · said 6 | — | Draft |

### 3.x Detail

#### FR-007 — Automatic payment matching
- **Preconditions:** a fee message with PromptPay QR was sent (FR-006); the receiving bank account or payment service can report incoming payments (INT-002, Q-009).
- **Main flow:**
  1. Parent pays using the QR.
  2. The system receives the payment confirmation.
  3. The system marks the matching fee paid and records the time.
- **Alternative / exception flows:**
  - E1: amount or reference does not match an open fee → payment listed for admin (FR-008). Who handles it: Q-023.
- **Postconditions:** fee status paid; the admin no longer checks the bank app for this payment.
- **Customer acceptance note:** a test payment made with the QR appears as paid without the admin touching it.

#### FR-013 / FR-014 — Make-up credits
- **Input fields & validation:**

  | Field | Type | Required | Rule / Format | Example (invented) |
  |---|---|---|---|---|
  | Class date and start time | Date-time | Yes | Existing class of the student | 2027-06-10 16:00 |
  | Notice received | Date-time | Yes | Not after class start | 2027-06-09 16:00 → credit granted (exactly 24 h) |
  | Credit expiry | Date | System | Missed class date + 30 days (BRL-002, Q-010) | 2027-07-10 |

- **Customer acceptance note:** an admin at Branch 2 can see and book a credit earned at Branch 1.

---

## 4. Business Rules

| ID | Rule | Applies to | Example (invented) |
|---|---|---|---|
| BRL-001 | A make-up credit is given only if the parent informs the branch **at least 24 hours before** the class. (S3 · said 1) Exceptions: Q-012. | FR-012, FR-013 | Class 2027-06-10 16:00. Notice 2027-06-09 16:00 → credit. Notice 2027-06-09 16:01 → no credit. |
| BRL-002 | A make-up credit must be used **within 30 days** of the missed class, otherwise it expires. (S3 · said 2) Day counting: Q-010. | FR-014, FR-016 | Missed 2027-06-10 → usable up to 2027-07-10 (⚠ inclusive end to confirm, Q-010). |
| BRL-003 | A make-up credit can be used **at either branch**. (S3 · said 3) Same course/level only: Q-011. | FR-015, FR-016 | Credit earned at Branch 1, booked into a Branch 2 class. |
| BRL-004 | A class has at most **⚠ 12 or 15** students — conflicting values (S2 · said 8: "max 12"; S3 · said 4: "max 15"). Make-up bookings count towards the limit. ⚠ Blocking Q-001. | FR-002, FR-003, FR-015 | If the limit is 12: a 13th enrolment is refused. |
| BRL-005 | Fees are per course per month. The fee notice is sent on the **25th** of the month. (S2 · said 2) Whether rules are the same at both branches: Q-002. Due date: Q-004. | FR-004, FR-006 | A student in Maths and English receives two fees for the month. |
| BRL-006 | The **second child** of the same parent gets **10%** off their fees. (S3 · said 6) Third child, which courses, cross-branch: Q-013. | FR-005 | Second child's course fee of 2,000 baht (invented) → 1,800 baht. |
| BRL-007 | A reminder is sent before the due date. Number of days: "a few days before" (S2 · said 5) → ⚠ Q-004. | FR-010 | — |
| BRL-008 | Late-payment handling: **not defined** ("we start chasing after a while, sometimes we stop the child joining class but it depends", S3 · said 7). ⚠ Blocking Q-003. | FR-011 | — |
| BRL-009 | Tutors see only their own classes and attendance, not fees. Admins see their own branch. The owner sees both branches. (S3 · said 8) Exception: make-up credits and class seats are visible across branches for booking (BRL-003). | FR-009, FR-016, FR-017, FR-018 | A Branch 1 admin cannot see Branch 2 unpaid fees. |
| BRL-010 | Student details are entered once and reused; no re-typing. (S2 · SA1 — designer observation) | FR-001 | — |
| BRL-011 | No refund after the **second lesson** of a course month. (S3 · said 5) Whether make-up lessons count: Q-014. | FR-020 | Refund request after the 2nd lesson of June → refused. |

---

## 5. Non-Functional Requirements

> Every NFR must have a **measurable target** and a **verification method**. The notes give targets only for access rules and the go-live date; other NFRs are listed with a question and must be agreed before signing.

| ID | Category | Requirement | Target / Threshold | Verification Method | Priority |
|---|---|---|---|---|---|
| NFR-SEC-001 | Security – AuthN | Staff sign-in | Each owner, admin and tutor has their own account. Method (e.g. password plus second step) to agree | Config review | M |
| NFR-SEC-002 | Security – AuthZ | Role- and branch-based access per BRL-009 (S3 · said 8) | Tutors: own classes only, no fees; admins: own branch; owner: both branches | Automated authorization tests | M |
| NFR-SEC-003 | Security – Data | Encryption | TLS 1.2+ in transit; encryption at rest — to confirm with architecture | Config scan | M |
| NFR-SEC-004 | Security – Audit | Audit log of fee, payment and make-up credit changes | Retention period to agree (Q-005) | Log inspection | M |
| NFR-PRV-001 | Privacy / Compliance | Personal data of children (7–15, S3 · said 9) and parents handled under PDPA, with parent consent (S3 · SA1) | Consent method, responsible person (Q-006) and retention (Q-005) to agree | Compliance checklist | M |
| NFR-SCL-001 | Scalability | Growth | About 300 students, 2 branches today (S1 · said 2); growth target Q-019 | Load test | S |
| NFR-REC-001 | Recoverability | Backup & restore | Acceptable data loss and downtime to agree (no target in notes) | Restore drill | M |
| NFR-CMP-001 | Compatibility | Devices | Computer and/or phone for staff — Q-021; parents use LINE only (S4 · said 2) | Cross-device test | M |
| NFR-AVL-001 | Availability | Service hours | No target in notes; to agree | Uptime monitoring | S |
| NFR-PERF-001 | Performance | Response time | No target in notes; to agree | Load test | S |

---

## 6. Data Requirements

| ID | Entity | Key Attributes | Classification | Retention | Owner |
|---|---|---|---|---|---|
| DATA-001 | Student | id, name, date of birth or age, branch, parent link | PII — minors (S3 · said 9) | ⚠ "forever" today (S3 · said 9) → Q-005 | Owner (responsible person Q-006) |
| DATA-002 | Parent | id, name, phone, LINE identifier, children | PII | Q-005 | Owner |
| DATA-003 | Class / course | id, branch, course, tutor, schedule, max size | Internal | Q-005 | Owner |
| DATA-004 | Enrolment | student, class, start/end month | Internal (linked to PII) | Q-005 | Admin per branch |
| DATA-005 | Monthly fee | student, course, month, amount, discount, due date, status | Confidential | Q-005 | Admin per branch |
| DATA-006 | Payment | fee, amount, time received, payer reference, match status; slip images if kept | Confidential / PII | Q-005 | Admin per branch |
| DATA-007 | Make-up credit | student, missed class, notice time, expiry, used in class, branch earned | Internal (linked to PII) | Q-005 | Admin |
| DATA-008 | Attendance | student, class, date, present/absent | Internal (linked to PII) | Q-005 | Tutor / Admin |

---

## 7. External Interfaces & Integrations

| ID | System | Direction | Protocol / Format | Frequency | Auth Method | Owner / Contact |
|---|---|---|---|---|---|---|
| INT-001 | LINE Official Account (one per branch, S2 · said 1) | Out (fee messages, reminders); In (to confirm, Q-020) | LINE Messaging API — to confirm in architecture | Monthly on the 25th, plus reminders | Channel access token (stored in secret store) | <<customer: owner of the LINE OA accounts>> |
| INT-002 | Bank or payment service confirming PromptPay payments (S1 · said 6) | In | To be decided (Q-009) | Per payment | To be decided | <<customer / provider: Q-009>> |

---

## 8. Constraints & Assumptions

| ID | Type | Statement | Impact if Wrong |
|---|---|---|---|
| CON-001 | Constraint | Must be working before the new term starts in May 2027 (S1 · said 7; exact date Q-018). | Scope must be cut or go-live missed. |
| CON-002 | Constraint | Parents communicate only through LINE OA; no new app for parents (S4 · said 2). | — |
| CON-003 | Constraint | First-version budget "around 150,000 to 250,000 baht" (S1 · said 7). | Scope must be reduced. |
| CON-004 | Constraint | Hosting: no preference, "whatever is safe and not too expensive" (S4 · said 5). | — |
| ASM-001 | Assumption | Enrolment conversations remain on LINE; admins enter enrolments in the system. | Parent self-enrolment would add scope. |
| ASM-002 | Assumption | Parents pay by PromptPay transfer only. | Other payment methods need manual handling (Q-009). |
| ASM-003 | Assumption | A bank or payment service can confirm PromptPay payments to the system (Q-009). | FR-007 cannot be met; admins keep matching by hand. |
| ASM-004 | Assumption | Customer provides cleaned Excel data for import if FR-019 is kept (Q-016). | Delays go-live. |
| ASM-005 | Assumption | Who runs the system after go-live is not decided ("we'll see", S1 · open 1) → Q-007. | Support plan cannot be priced. |

---

## 9. Reporting (if any)

| ID | Report | Audience | Fields / Measures | Filters | Frequency | Format |
|---|---|---|---|---|---|---|
| RPT-001 | Unpaid fees | Owner, Admin | student, course, month, amount, days since due | Branch (admin: own only), month | On demand | Screen |
| RPT-002 | Open make-up credits | Owner, Admin | student, branch earned, missed class, expiry | Branch, expiring soon | On demand | Screen |

---

## 10. Release Acceptance Criteria

The release is accepted when:
1. All **Must** requirements pass their acceptance tests in UAT.
2. No open Critical/High defects; Medium defects have an agreed fix date.
3. All **M** NFRs meet target with evidence attached.
4. Security scan reports show no unresolved Critical/High findings.
5. Runbook and handover documents delivered.

---

## 11. Glossary

| Term | Definition |
|---|---|
| LINE OA | LINE Official Account: the business account each branch uses to chat with parents. |
| LINE Messaging API | The service LINE provides so a system can send messages from a LINE OA automatically. |
| PromptPay QR | Thai national QR code for bank transfers; the parent scans it in their banking app. |
| Payment matching | Linking a received payment to the fee it pays, so the fee shows as paid. |
| Make-up credit | The right to attend one replacement class after an absence notified in time (BRL-001). |
| PDPA | Thailand's Personal Data Protection Act. |
| PII | Personally identifiable information: data that identifies a person, e.g. name or phone number. |
| TLS | Encryption of data while it travels over the internet. |
| AuthN / AuthZ | Authentication (proving who you are) / authorization (what you are allowed to see and do). |
| MoSCoW | Priority scale: Must, Should, Could, Won't (this release). |
| UAT | User acceptance test: the customer tests the system before go-live. |

---

## 12. Sign-off

| Role | Name | Signature | Date |
|---|---|---|---|
| Customer Business Owner | | | |
| Customer IT / Security | | | |
| System Analyst | | | |
