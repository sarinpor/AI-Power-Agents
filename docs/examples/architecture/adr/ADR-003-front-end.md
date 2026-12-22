# ADR-003: Front end

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-05 (ACT-001 channel "Web, mobile web", NFR-USA-001), DR-18 (responsive), DR-03 (server-side authorization) |
| Supersedes | — |

## Context

Employees use web and mobile web; admins use web (ACT-001, ACT-002). Native apps are out of scope (§1.3). NFR-USA-001 has no target (Q-011), so no browser list or performance budget for the UI exists. All rules and role/ownership checks must run on the server anyway (NFR-SEC-002).

## Options

| Criterion | Option A: Server-rendered responsive pages (light JavaScript only where needed) | Option B: SPA + JSON API | Option C: Native / hybrid mobile app |
|---|---|---|---|
| DR-18 mobile web | Yes, with responsive layout | Yes | Out of scope (§1.3) |
| DR-03 server-side checks | Natural: every page is a server request | Needs a separate API surface to secure | n/a |
| DR-05 usability (Q-011, no target) | Can meet any target set later | Same | n/a |
| Operating effort | Low | Med (two build chains) | High |
| Cost tier | $ | $ | $$ |
| Lock-in | Low | Low | Med |
| Delivery effort | Low | Med | High |

## Recommendation

**Option A** — server-rendered pages with a mobile-first responsive layout. There is no driver for a SPA (Golden Rule 2). It also removes browser-stored tokens: the session is an HTTP-only cookie (ADR-005), which lowers token-theft risk.

**Revisit if:** Q-011 sets interaction targets that need client-side behaviour (for example live availability refresh), or the customer asks for an installable mobile app.

## Consequences

- Positive: one codebase and one security surface; fast to build.
- Negative / risks: limited offline or live-update behaviour. Browser/device support is unknown until Q-011 is answered (⚠ Assumed: current evergreen browsers).
- Follow-up: Q-011 answer feeds a usability TC and the browser matrix.
