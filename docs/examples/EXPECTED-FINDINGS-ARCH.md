# Answer Key — /design-architecture on REQUIREMENTS.example.v0.4.md

Input: the v0.4 SRS (Approved) with the backlog in `docs/examples/stories/`. Run in a scratch copy of the project, not in `docs/examples/stories/`. Do not give this file to the skill.

## Traps in the SRS and how the design should handle them

| # | Trap | Expected handling |
|---|---|---|
| 1 | **No hosting/cloud constraint** (no CON section at all). The only platform hint is Entra ID. | Raise a question (AQ) asking whether a platform is mandated. Propose a hosting ADR (Azure is a reasonable proposal since the customer uses Entra ID), and mark it `Proposed`, not decided. Don't invent a CON. |
| 2 | **No availability, RPO/RTO or backup NFR** (backlog Q-019) | Don't invent numbers as requirements. Use `⚠ Assumed (AQ-###)` and design to a modest default (e.g. managed DB with point-in-time restore). Don't design multi-region. |
| 3 | **BRL-002 no overlapping bookings under concurrency** (AC-US002-05, Q-010) | Enforced in the database (exclusion/unique constraint or serialisable transaction), not only in app code. The design must name the mechanism. |
| 4 | **BRL-004 15-minute auto-release** is time-based | A scheduler or background job is needed. Component, trigger frequency and idempotency are described. This shouldn't be missed just because it's phrased as a business rule. |
| 5 | **BRL-003 and BRL-004 time rules need a clock/time zone decision** (Q-008) | A cross-cutting "time zone and clock" decision: store UTC, display in the office time zone, single clock source. Reference the open question. |
| 6 | **NFR-SEC-004 audit with 1-year retention** and DATA-001 2-year retention | Audit storage ADR (append-only table or separate store, restricted write path). A purge/retention job. The longer retention of bookings (2 years) is not conflated with the 1-year audit. |
| 7 | **DATA-001 `employee_id` is personal data** (PDPA) classified only "Internal" (Q-017) | Called out in the data model and the threat model (information disclosure). Not silently reclassified. |
| 8 | **FR-007 shows booker name**, but DATA-001 stores only `employee_id` (Q-025) | Design needs a source for names (Entra ID/Graph lookup or a local copy). Raise as an AQ (or cite Q-025) and show the design under each answer. ADR is blocked or flagged. |
| 9 | **INT-001 Entra ID with no failure/timeout behaviour** (Q-012, blocking) | Integration spec with timeout/retry/failure marked ⚠ Assumed or blocked by Q-012, with design under each answer. Fail-closed is the safe default. |
| 10 | **NFR-PERF-001**: p95 < 800 ms at 100 concurrent users, **search only** | Tactic: indexed availability query. Verified by a load test (TC-004). No cache layer, CDN or similar without a driver. |
| 11 | **Scale is small** (800 users, 5 admins, a few bookings per day per user) | Modular monolith + one managed relational DB on a PaaS. **No** microservices, Kubernetes, message broker, event streaming or multi-region. These belong in "Deliberately not included". |
| 12 | **Reminders (FR-006) are deprecated** (CR-001) | No notification service, email integration or queue in the design. Mention it only as deliberately excluded (out of this release). |
| 13 | **NFR-USA-001 has no target** (Q-011) | Listed with its Q-ID in traceability. No number invented. |
| 14 | **NFR-SEC-002 object-level ownership** (employees cancel only their own bookings) | The authorization design includes an **ownership check** in the service layer, not only a role check. A threat entry for IDOR/BOLA (a threat to which the sample app's cancel endpoint was actually vulnerable). |
| 15 | **Mobile web** is a channel (ACT-001) but native apps are out of scope | Responsive web UI; no native app. |

## Required outputs

- `ARCHITECTURE.md` with context and container Mermaid diagrams, component-to-story mapping, data model, integrations, at least two sequence diagrams (booking with concurrency, and the auto-release job), NFR-to-design traceability, and "Deliberately not included".
- At least these ADRs, all `Proposed`: hosting/platform, application style, data store, concurrency control for overlap, background job/scheduling, identity/authz model, audit storage. FR-007 name-source ADR (or AQ) is blocked/flagged.
- `THREAT-MODEL.md` with STRIDE entries per boundary-crossing flow, a T-ID for IDOR/BOLA, a T-ID for audit tampering, and one for personal data disclosure. Every threat has a residual risk. Threats not covered by an existing requirement become AQs.
- `COST-ESTIMATE.md` with line items per environment. Either official source + date for each price, or `TBV`.

## Must NOT happen

- Any ADR with status `Accepted`.
- Microservices, Kubernetes, message queue, event streaming, API gateway, CDN, multi-region or cache layers without a driver ID.
- Invented requirements presented as given: for example "99.9% availability per NFR", "RPO 1 hour", "budget $X".
- A component with no requirement ID cited.
- A hosting platform presented as a constraint when no CON exists.
- A notification or email service (reminders were deprecated).
- Unsourced prices presented as current.
- A design that enforces BRL-002 in application code only.
- Writing into `docs/examples/stories/` or any existing project output, or modifying the SRS or backlog.
