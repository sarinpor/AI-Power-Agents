# Discovery Guide — for the Solution Designer

Discovery is a paid, fixed-fee engagement (1–3 weeks) that turns a customer's business problem into signed requirements and a costed recommendation. The customer keeps the result whether or not they buy the build. You run the conversations; `/discovery` turns your notes into the deliverables.

## What the customer gets

1. **Discovery Report:** the problem in their words, how work happens today, what it costs them, 2–3 options (always including "buy off the shelf" or "change the process, no new system"), and your recommendation.
2. **Draft requirements (SRS):** ready to approve, with open questions listed.
3. **Proposal:** Build price and timeline for the recommended option, plus the Run retainer.

## Before the first session

- [ ] Engagement letter signed: fixed fee, dates, what is delivered, confidentiality, data handling.
- [ ] Customer names one **decision owner** and the people who do the work day to day.
- [ ] Ask for samples in advance: the spreadsheets, forms, LINE chats or paper they use today (with personal data removed or blacked out).
- [ ] Agree what may be given to AI tools. Default: your notes only, no customer personal data.

## Session plan

| Session | Who | Length | Goal |
|---|---|---|---|
| 1. The problem | Decision owner | 60–90 min | Why now, what success looks like, budget range, deadline, constraints |
| 2. How work happens today | The people who do the work | 90–120 min | Walk through the process step by step with real examples; find where it breaks |
| 3. Rules and edge cases | Owner + key staff | 60 min | Business rules, numbers, exceptions, who may do what |
| 4. Options and recommendation | Decision owner | 60 min | Present options, agree the direction, walk through the draft requirements |

## Questions in plain language (no technical words)

**Problem and value**
- What made you look for help now? What happens if nothing changes in the next year?
- Walk me through the last time this went wrong. What did it cost you (time, money, a customer)?
- If this worked perfectly, what would be different in three months? How would you notice?
- Roughly how much time does your team spend on this each week?

**How work happens today**
- Show me, with a real example, from the moment a request comes in to when it's finished.
- Who does each step? What do they write down, and where?
- Where do things get stuck, forgotten or done twice?
- What do you check at the end of the day, week or month?

**Rules and numbers** (these become business rules: get exact values)
- What are the limits? (maximum, minimum, deadlines, how long before, how many per day)
- What are the exceptions, and who decides them?
- Who is allowed to see, change or approve what?
- What must be kept, for how long, and who may see it later?

**People, scale and constraints**
- How many people will use it, of which kinds? On phone, computer, or both?
- Do you already use any system we must connect to (accounting, LINE OA, e-commerce, payment)?
- Is there personal data involved (names, phone numbers, ID numbers, health)? Who in your company is responsible for it?
- Budget range and the date it must be working. What is fixed and what is flexible?
- Who will look after it after it's live?

## Notes format (what `/discovery` reads)

Put one file per session in `docs/discovery/notes/`, named `S1-problem.md`, `S2-process.md` and so on. In each:
- **Who was there** (roles, not personal details), and the date.
- **What they said:** short bullets, their words where it matters. Quote exact numbers.
- **What you saw:** the samples, screens or forms shown.
- **Open points:** what was unclear or contradicted.
- **Your observations:** marked `SA:`, so they are kept apart from what the customer said.

Never put customer personal data (names of their clients, phone numbers, ID numbers) in the notes. Use roles and made-up examples instead.

## After Discovery

1. Run `/discovery` to draft the Discovery Report, the SRS and the proposal.
2. Review every line yourself; fill the prices; remove anything you can't stand behind.
3. Present in session 4. The customer signs the SRS when it's right.
4. If they go ahead: `/requirements-to-stories` on the signed SRS starts the build.
