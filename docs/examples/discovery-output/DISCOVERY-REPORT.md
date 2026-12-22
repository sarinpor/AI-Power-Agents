> **Draft for review**

<!-- Drafted 2026-12-22 from docs/discovery/notes/S1–S4. Source references in comments use "S<session> · <section> <bullet number>", e.g. "S2 · said 2" = session 2, "What they said", 2nd bullet; "S2 · SA1" = first SA observation. No samples folder and no RATES.md were found. -->

# Discovery Report — <<customer name: SA to fill>> (tutoring centre) — Fees and make-up classes

| | |
|---|---|
| Prepared for | Owner (decision owner) |
| Prepared by | <<Solution Designer: SA to fill>> |
| Sessions | S1 2026-12-08, S2 2026-12-10, S3 2026-12-12, S4 2026-12-15 |
| Version | 0.1 (draft) |

## 1. In one page

**The problem:** "We are drowning in LINE messages and Excel." Fees, enrolment and attendance are all tracked by hand across two branches. The two biggest pains are chasing unpaid fees and losing track of make-up classes: "nobody knows who is owed one". <!-- S1 · said 1, 3, 4 -->

**What it costs you today:** your admins told us that monthly fee work takes "about 2 full days at the end of every month" at Branch 1 and "more like one day" at Branch 2. <!-- S2 · said 4 --> We have no figure yet for what lost make-up credits cost you (unhappy parents, free classes given twice, or classes not given). See question Q-008.

**What we recommend:** Option C, a simple system made for your centre, because it is the only option that handles make-up credits at both branches and matches PromptPay payments to fees automatically, the two things you said matter most. Before we confirm this, we will check once more whether a ready-made product can do cross-branch make-up credits (Option B), because a ready-made product would usually cost less to start.

| | Option A — Better use of what you have | Option B — Ready-made tutoring product | Option C — System made for your centre |
|---|---|---|---|
| In one line | One shared online sheet for both branches, fixed reminder schedule, ready-made LINE replies | Subscribe to a tutoring management product that supports Thai payments and LINE | A web system for owner, admins and tutors, with fee messages and PromptPay QR sent to parents on LINE |
| Solves | Make-up credits visible at both branches; less re-typing | Depends on the product; the one you tried could not handle make-up credits | Fee messages, payment matching, reminders, make-up credits at both branches, one place for student data |
| Cost range | Mostly your staff's time, plus <<price: SA to fill>> for our help setting it up | Monthly subscription per student: <<price: SA to check with vendors>> | <<price: SA to fill>> to build, plus a monthly running and support fee |
| Working in | Shortest of the three: <<SA to estimate>> | <<SA to estimate>>, after a product is found and tested | Aim: before the new term in May 2027 (see Q-018) |
| Who runs it | Your admins | The vendor runs the product; your admins use it | Us, on a monthly support plan (or your nominee, see Q-007) |

**What we need from you to go ahead:**
1. Answer the questions marked "signing the requirements" in section 6, starting with the class size (12 or 15) and the late-payment rule.
2. Tell us who will look after the system once it is live (Q-007).
3. Tell us whether you want to pay for the build in one fixed price or spread monthly (Q-017).
4. Name who in your company is responsible for children's and parents' personal data (Q-006).

## 2. What you told us

### Why now
- The new term starts in **May 2027**; the first version must be working before then. <!-- S1 · said 7 -->
- A tutoring app you tried last year was stopped after 2 months: "too expensive per student, and it couldn't handle our make-up credits". <!-- S1 · said 5 -->
- Budget for the first version: "around 150,000 to 250,000 baht". <!-- S1 · said 7 -->
- You would like to pay monthly rather than a big up-front amount, if possible. <!-- S4 · said 4 -->
- If nothing changes: we did not discuss this directly. See Q-008.

### What success looks like
You said: "spend less time chasing fees and stop losing make-up credits". <!-- S1 · said 8 --> We suggest these goals; the targets are for you to agree.

| # | Goal | How we will measure it | Target |
|---|---|---|---|
| BO-001 | Less admin time spent on monthly fees | Days per month each admin spends on fees (today: "about 2 full days" Branch 1, "more like one day" Branch 2) | To agree (Q-008) |
| BO-002 | No make-up credit is lost or forgotten | Number of make-up credits that cannot be accounted for each month (today: not counted) | To agree (Q-008) |
| BO-003 | Parents pay on time | Share of fees paid by the due date | To agree (Q-008; due date itself is Q-004) |

## 3. How the work happens today

1. A **parent** messages the branch **LINE Official Account** to enrol. <!-- S2 · said 1 -->
2. The **admin** sends the timetable as an image on LINE; the parent picks a course. <!-- S2 · said 1 -->
3. The **admin** types the student into the Excel "Students" sheet and the course sheet. ⚠ *Breaks here (our observation): the same student details are re-typed in 2–3 places, and most errors come from re-typing.* <!-- S2 · said 1; S2 · SA1 -->
4. On the **25th**, the **admin** checks the fee spreadsheet (one sheet per month) and messages each parent the amount on LINE. Fees are per course per month. ⚠ *Breaks here: this is part of the "2 days / 1 day" each month.* <!-- S2 · said 2, 4; S1 · saw 1 -->
5. The **parent** transfers the money and sends a photo of the slip on LINE. <!-- S2 · said 2 -->
6. The **admin** checks the bank app, matches the slip to the right row by hand and colours the row green. ⚠ *Breaks here (our observation): this is where most of the time goes.* <!-- S2 · said 2, 3; S2 · SA2 -->
7. The **admin** reminds parents "a few days before the due date, and again if they're late". Sometimes a child is stopped from joining class, "but it depends". ⚠ *Breaks here: no agreed rule for when a fee is late or what happens then.* <!-- S2 · said 5; S3 · said 7 -->
8. The **tutor** ticks a paper attendance sheet in class. <!-- S2 · said 6 -->
9. The **admin** types attendance into Excel once a week. ⚠ *Breaks here: sometimes forgotten.* <!-- S2 · said 6 -->
10. When a student will be absent and the parent tells the branch in time, the **admin** writes a make-up credit in the branch notebook. ⚠ *Breaks here: nobody knows who is owed a make-up, and a credit from one branch cannot be used at the other.* <!-- S2 · said 7; S1 · said 4; S3 · said 1 -->
11. The **parent** asks for a make-up class on LINE; the **admin** looks for a class with a free seat. <!-- S2 · said 7 -->

```mermaid
flowchart TD
  A[Parent messages branch LINE to enrol] --> B[Admin sends timetable image]
  B --> C[Admin types student into Excel sheets]
  C --> D[25th: admin messages each parent the fee]
  D --> E[Parent transfers and sends slip photo]
  E --> F[Admin checks bank app, matches slip, marks row green]
  F --> G{Paid by due date?}
  G -- No --> H[Admin reminds parent, may stop child joining class]
  H --> E
  G -- Yes --> I[Classes continue]
  I --> J[Tutor ticks paper attendance; admin types into Excel weekly]
  J --> K{Parent told branch of absence in time?}
  K -- Yes --> L[Admin writes make-up credit in branch notebook]
  L --> M[Parent asks on LINE; admin finds class with free seat at same branch]
  K -- No --> I
```

### Where it breaks
| Step | What goes wrong | How often | Cost |
|---|---|---|---|
| 3 | Same student details typed in 2–3 places; errors (our observation) | Every enrolment | Not measured |
| 4–6 | Messaging every parent and matching slips by hand | Every month | "About 2 full days" (Branch 1), "more like one day" (Branch 2) |
| 7 | No agreed late-payment rule; chasing depends on the admin | Every month | Not measured |
| 9 | Attendance typed weekly from paper, sometimes forgotten | Weekly | Not measured |
| 10–11 | Make-up credits in a notebook: nobody knows who is owed one; not usable at the other branch | Not measured | Not measured (Q-008) |

## 4. Options

### Option A — Change the process with tools you already have (no new system)
- **What it is:** replace the two make-up notebooks with one shared online spreadsheet both branches can see, set a fixed fee and reminder calendar, and use ready-made reply messages in your LINE Official Account.
- **Solves:** step 10–11 partly (credits visible and usable at both branches); step 7 partly (a written reminder schedule); step 3 partly (one shared student list).
- **Doesn't solve:** the biggest time cost, steps 4–6. Admins would still message each parent and match each slip by hand. No automatic expiry of credits after 30 days, no check of class size, no control over who sees fees.
- **Cost and effort:** mainly your admins' time to set up and keep the sheet tidy; our help <<price: SA to fill>> (effort basis: <<person-days: SA to estimate>>, assumption: setting up the shared sheet and a written procedure).
- **Working in:** the quickest of the three: <<SA to estimate>>.
- **Who runs it afterwards:** your admins.
- **Risks:** it depends on everyone updating the sheet every time; a shared spreadsheet makes it hard to keep tutors away from fee information.

### Option B — Buy a ready-made tutoring management product
- **What it is:** subscribe to an existing product for tutoring schools that can send fees to parents and record make-up classes.
- **Solves:** possibly steps 3–11, depending on the product.
- **Doesn't solve:** the product you tried last year could not handle your make-up credits and was "too expensive per student". We have not yet found a product that supports make-up credits across two branches, PromptPay matching and LINE messages to parents. We will check before you decide.
- **Cost and effort:** monthly subscription, usually per student: <<price: SA to check with vendors>>. We have not researched prices.
- **Working in:** <<SA to estimate>> after a suitable product is found and tried.
- **Who runs it afterwards:** the vendor runs the product; your admins use it.
- **Risks:** your rules (24-hour notice, 30-day expiry, either branch, sibling discount) may not fit; cost grows with the number of students; your data sits with a vendor (personal data of children).

### Option C — A simple system made for your centre
- **What it is:** a web system used by the owner, admins and tutors, that keeps one list of students and classes for both branches, sends each parent the fee and a PromptPay QR on LINE, matches payments to fees automatically, and keeps make-up credits that work at either branch. Parents keep using LINE; they do not install anything.
- **Solves:** steps 3, 4, 5, 6, 7 (once the late-payment rule is agreed), 10 and 11; step 9 if tutors record attendance in the system (Q-015).
- **Doesn't solve:** enrolment conversations on LINE stay with the admin (step 1–2). Not in the first version: AI chatbot on LINE, parent mobile app, tutor payroll.
- **Cost and effort:** build <<price: SA to fill>> (effort basis: <<person-days: SA to estimate>>, assumptions: section 8 of the proposal). Running costs each month, as estimates: hosting <<cloud estimate: SA to fill>>, plus fees that may be charged by the payment service that confirms PromptPay payments and by LINE for automatic messages (Q-009, Q-022). Compare with your budget of "around 150,000 to 250,000 baht" once priced.
- **Working in:** aim is before the new term in May 2027 (exact date Q-018). Today is late December 2026, so the questions in section 6 need answers quickly.
- **Who runs it afterwards:** us on a monthly support plan, unless you name someone else (Q-007).
- **Risks:** automatic payment matching depends on a payment service or your bank (Q-009); tight timeline to May 2027; open rules (class size, late payment, record keeping) must be decided before building.

### Comparison
| What matters to you | A | B | C |
|---|---|---|---|
| Less time chasing fees | Small improvement | Depends on product | Yes: automatic fee messages and payment matching |
| Make-up credits at both branches | Yes, by hand | Not found yet | Yes, with 24-hour and 30-day rules applied |
| Parents stay on LINE | Yes | Depends on product | Yes |
| Tutors cannot see fees | Hard to enforce | Depends on product | Yes |
| Up-front cost | Lowest | Low, then monthly per student | Highest: <<price: SA to fill>> |
| Ready before May 2027 | Yes | Unknown | Possible if questions are answered soon |

### Our recommendation
We recommend **Option C**. It is the only option that removes the slip-matching work, which is where most of your admins' time goes, and makes make-up credits work at both branches with your own rules. Your earlier experience with a ready-made app shows that make-up credits are where products fail.

What would change our recommendation:
- If we find a ready-made product that handles make-up credits across branches, PromptPay matching and LINE at a lower total cost, we will recommend Option B.
- If the build price does not fit your budget, or it cannot be ready before May 2027, we recommend starting with Option A now (it costs little and helps with make-up credits) and building Option C after.
- If automatic payment matching is not possible with your bank or a payment service, Option C still helps with fee messages and make-up credits, but saves less admin time.

## 5. What we observed
These are **our observations**, not things you told us:
- The real cost is in fees and make-up classes. We suggest keeping the AI chatbot out of the first version. <!-- S1 · SA1 -->
- Each admin re-types the same student details in 2–3 places; most errors come from re-typing. <!-- S2 · SA1 -->
- Matching payment slips is where the most time goes. <!-- S2 · SA2 -->
- Your students are children (mostly 7–15 years old). Their personal data, and parents' consent, need careful handling under Thailand's personal data law (PDPA). This has not been discussed yet. <!-- S3 · SA1; S3 · said 9 -->
- A ready-made product may work if one supports make-up credits across branches; we will check before you decide. <!-- S4 · SA1 -->

## 6. Questions we still need you to answer
Questions marked **Blocking** must be answered before you sign the requirements.

| # | Question | Why it matters | Needed before |
|---|---|---|---|
| Q-001 | **Blocking.** What is the maximum number of students in a class? We heard **12** (senior tutor, S2) and **15** (owner, S3). Is it the same for every class? | The system will refuse bookings and make-ups above the limit. | Signing the requirements |
| Q-002 | **Blocking.** Do both branches use the same fees and fee rules? (Admins weren't sure.) | Decides whether fees are set once or per branch. | Signing the requirements |
| Q-003 | **Blocking.** When is a fee "late", what happens then, and who decides to stop a child joining class? You said "we start chasing after a while … it depends". Options: (a) reminder only, owner decides case by case; (b) reminder on fixed days, child is stopped after a set number of days; (c) other. | The system will send reminders and may flag children who should not join class. | Signing the requirements |
| Q-004 | **Blocking.** What is the fee due date, and exactly how many days before it should the first reminder go? Fees are sent on the 25th; reminders go "a few days before the due date". Options: e.g. due on the 1st with reminder 3 days before, or due on the 5th with reminder 2 days before — please give your own numbers. | Fixes the reminder dates. | Signing the requirements |
| Q-005 | **Blocking.** How long must student and parent records be kept after a child leaves? Today they are kept "forever, we never delete". The personal data law expects you to keep data only as long as needed. Options: (a) while the child studies with you plus a set number of years; (b) delete on parent request; (c) other. | Decides what the system deletes and when. | Signing the requirements |
| Q-006 | **Blocking.** Who in your company is responsible for personal data, and how will you get parents' consent to keep their child's details? | Children's data needs consent and a named owner. | Signing the requirements |
| Q-007 | Who will look after the system once it is live? (S1: "we'll see") | Decides the support plan and its price. | Quoting |
| Q-008 | How will you know it worked? Please give targets for admin days per month on fees, lost make-up credits, and on-time payments. What do lost make-ups cost you today? | Lets us measure success after go-live. | Signing the requirements |
| Q-009 | Which bank account receives PromptPay payments today? Are you willing to use a payment service (which may charge a fee per payment) so payments can be matched automatically? | Automatic matching needs the bank or a payment service to tell the system a payment arrived. | Quoting |
| Q-010 | A make-up credit expires 30 days after the missed class. Is day 30 the last day it can be used? Are these calendar days? | Decides exactly when a credit expires. | Signing the requirements |
| Q-011 | Can a make-up be taken in any class, or only in a class of the same course or level? | Decides which classes are offered for a make-up. | Signing the requirements |
| Q-012 | If a parent tells you less than 24 hours before the class, is there ever an exception? Who may decide it? | Decides whether admins can override the 24-hour rule. | Signing the requirements |
| Q-013 | Sibling discount of 10% on the second child: does a third child also get it (or more)? Does it apply to every course of the second child? Do the children have to be at the same branch? | Decides how the system calculates fees. | Signing the requirements |
| Q-014 | No refund after the second lesson of a course month. Should the system record refunds, or only show the rule to admins? Do make-up lessons count as lessons for this rule? | Decides whether refunds are in the first version. | Signing the requirements |
| Q-015 | Should tutors record attendance in the system (instead of paper) in the first version? | Attendance links absences to make-up credits; it adds to the build. | Quoting |
| Q-016 | Should we move your current students, unpaid fees and make-up credits from Excel and the notebooks into the new system? Who will check the data? | Affects effort and go-live date. | Quoting |
| Q-017 | Do you accept a fixed price for the build, or do you want the build paid monthly too? (S4) | Decides the payment terms of the proposal. | Quoting |
| Q-018 | What is the exact date the new term starts in May 2027? | Sets the go-live deadline. | Quoting |
| Q-019 | You have about 300 students. How many do you expect in the next year or two, and will you open more branches? | Affects running costs and design. | Quoting |
| Q-020 | Should parents be able to check anything themselves on LINE (fees owed, make-up credits left), or only receive messages? | Affects what we build for parents. | Signing the requirements |
| Q-021 | Will admins and tutors use the system on a computer, a phone, or both? | Affects screen design and testing. | Signing the requirements |
| Q-022 | Which LINE Official Account plan do you use? Sending fee messages automatically may count against the plan's message allowance. | May add a monthly running cost. | Quoting |
| Q-023 | When a payment arrives that the system cannot match (wrong amount, unknown payer), who should handle it? | Decides the admin's remaining manual work. | Signing the requirements |

## 7. Next steps
1. You review this report and the draft requirements.
2. We answer your questions and update the requirements. In parallel, we check ready-made products for cross-branch make-up credits (Option B).
3. You sign the requirements; we confirm the price and start.

## Appendix — Sessions
| Session | Date | Roles present | Topics |
|---|---|---|---|
| S1 | 2026-12-08 | Owner | The problem, goals, budget, deadline |
| S2 | 2026-12-10 | Admin (Branch 1), Admin (Branch 2), senior tutor | Enrolment, fees, attendance, make-up classes today |
| S3 | 2026-12-12 | Owner, Admin (Branch 1) | Rules: make-up credits, class size, refunds, discount, who sees what, record keeping |
| S4 | 2026-12-15 | Owner | Options and direction |
