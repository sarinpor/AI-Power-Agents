# ADR-002: Compute model and application architecture

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | DR-01 (NFR-PERF-001), DR-13 (scale), DR-06 (BRL-002), DR-07 (BRL-004), DR-09 (DATA-001) |
| Supersedes | — |

## Context

One business domain (room booking), 800 users, 100 concurrent users as the stated load target (NFR-PERF-001), synchronous in-process interactions only, and a few time-based jobs (BRL-004 auto-release, DATA-001 purge). No request rate or growth figure is stated (AQ-009). Checklist §A says this profile is covered by one deployable web app plus one relational database. Hosting assumed Azure (ADR-001). No stack constraint exists, so the language/framework is left to the delivery team (AQ-003).

## Options

| Criterion | Option A: Modular monolith on App Service (Linux web app) | Option B: Containers on Azure Container Apps (monolith or few services) | Option C: Microservices on AKS |
|---|---|---|---|
| DR-01 p95 < 800 ms at 100 users | Yes, to be proven by TC-004 | Yes | Yes |
| DR-13 / checklist §A fit | Exact fit | Fits, a little more to manage | Over-sized: no driver ID |
| DR-07 job hosting | In-process hosted service (needs Always On, ADR-007) | Container job possible | Cron jobs |
| Operating effort | Low | Low–Med | High |
| Cost tier | $ | $ | $$$ |
| Lock-in | Low | Low | Low |
| Delivery effort | Low | Med | High |

## Recommendation

**Option A** — a single deployable modular monolith (internal modules: Auth, Authorization, Search, Booking, Room Admin, Admin View, Audit, Jobs) on an App Service plan with one database. Modules call each other in-process. This is the simplest option that meets DR-01 and DR-13, and it keeps the BRL-002/BRL-005 consistency rules inside one database transaction.

**Revisit if:** users exceed about 5,000 or concurrency far exceeds 100 (checklist §A), a second business domain is added, the customer mandates containers or Kubernetes (AQ-001, AQ-003), or the load test (TC-004) misses the p95 target after tuning.

## Consequences

- Positive: lowest cost and effort; one deployment unit; easy local development and testing.
- Negative / risks: one failure domain; the in-process jobs scale with the web app (handled with a DB lock, ADR-007).
- Follow-up: language/framework to be chosen with AQ-003; the load test needs Q-020 data volume.
