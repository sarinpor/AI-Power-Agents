# Architecture Checklist

## A. Proportionality: right-size the design

| Signal in the SRS | Usually enough | Needs a driver ID to go beyond |
|---|---|---|
| < 5,000 users, < 200 concurrent, a single business domain | One deployable web app/API (modular monolith) plus one relational DB | Microservices, service mesh |
| No stated availability or availability ≤ 99.9% | Single region, managed PaaS with built-in zone redundancy where it's cheap | Multi-region, active-active |
| Low request volume (< 50 req/s) | PaaS app service / serverless containers | Kubernetes cluster |
| A few scheduled tasks | Platform scheduler / timer-triggered function / in-app job with a distributed lock | Message broker, workflow engine |
| Synchronous calls between internal modules | In-process calls | Event bus / streaming |
| ≤ 1 ops person on the customer side | Managed services, minimal moving parts | Self-managed clusters/VMs |

## B. Usual decision set

| # | Decision | Typical options |
|---|---|---|
| 1 | Hosting platform | Customer's existing cloud · Azure · AWS · GCP · on-prem (check CON first) |
| 2 | Compute model | PaaS web app · serverless containers · functions · VMs · Kubernetes |
| 3 | Application architecture | Modular monolith · front end + API · microservices |
| 4 | Front end | Server-rendered · SPA + API · mobile-web responsive |
| 5 | Primary data store | Managed PostgreSQL / SQL Server / MySQL · document DB |
| 6 | Identity & access | Customer IdP via OIDC/SAML · app roles vs. groups · session vs. token |
| 7 | Background / scheduled work | Platform scheduler · timer function · in-app scheduler with lock · queue + worker |
| 8 | Concurrency control | DB constraint (unique/exclusion) · transaction isolation · optimistic locking · app-level lock |
| 9 | Audit storage | Same DB append-only table · separate log store · immutable/WORM storage |
| 10 | Observability | Platform-native logs/metrics/alerts · third-party APM |
| 11 | Secrets & config | Cloud key vault / secrets manager · platform env settings |
| 12 | CI/CD & environments | Pipelines, IaC tool, number of environments, promotion and approval gates |
| 13 | Backup & recovery | Platform PITR · scheduled backups · geo-redundant copies (only against an RPO/RTO) |

## C. STRIDE prompts

| Threat | Ask | Typical controls |
|---|---|---|
| **S**poofing | Can someone pretend to be a user, service or IdP? | OIDC with validated issuer, audience, signature and expiry; managed identities between services |
| **T**ampering | Can data or requests be altered, including the audit log? | TLS; server-side validation; append-only audit with restricted write path; DB permissions |
| **R**epudiation | Can a user deny an action? | Audit entries with user, time and before/after; clock source; log retention |
| **I**nformation disclosure | Can someone see data they shouldn't (other users' bookings, PII in logs, errors)? | Object-level authorization; field minimisation; log scrubbing; generic error messages; encryption at rest |
| **D**enial of service | Can one user or bot exhaust the system? | Rate limiting; pagination; query limits; platform DDoS protection; autoscale caps |
| **E**levation of privilege | Can an employee perform admin actions or act on others' records? | Server-side role checks on every endpoint; deny by default; **object-level ownership checks (IDOR/BOLA)**; admin role from IdP claims |

## D. Final gate

- [ ] Every component cites at least one requirement ID. Nothing is uncited.
- [ ] Every Must NFR has a tactic, an implementing component and a verification method (TC/DoD).
- [ ] Every NFR without a target is listed with its Q/AQ-ID, and no number has been invented for it.
- [ ] Every INT has timeout, retry and failure behaviour, or an AQ-ID.
- [ ] Every DATA item holding personal data has a storage location, encryption, access control and a retention/purge mechanism.
- [ ] Every time-based business rule has a scheduler or job design.
- [ ] Every uniqueness/overlap rule has a concurrency-safe enforcement point.
- [ ] Every restricted action has a server-side role and **ownership** check in the design.
- [ ] Every STRIDE threat has a mitigation and a residual risk. Medium/High risks are listed in the report.
- [ ] Any complexity beyond §A has a driver ID in its ADR.
- [ ] Every price has a source and date, or is marked TBV.
- [ ] Every ADR is `Proposed` (or `Proposed — blocked by Q-###`). None has been set to Accepted by you.
- [ ] CON items are honoured. A missing hosting constraint has been raised as a question.
