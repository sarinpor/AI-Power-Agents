# Solution Architecture — Meeting Room Booking (PRJ-DEMO)

| Field | Value |
|---|---|
| Based on | SRS v0.4 (Approved, 2026-11-30, CR-001), backlog generated 2026-11-30 |
| Version | 0.1 |
| Status | Proposed |
| Architect | AI-assisted (Claude) — reviewed by SA: *pending* |

**Backlog status:** 4 blocking questions are open (Q-002, Q-012, Q-025 on Must items; Q-011 on a Should item). One new blocking architecture question: AQ-001 (hosting platform). This design is a proposal. No ADR is Accepted.

---

## 1. Summary

A room-booking web system for 800 employees and 5 facility admins. It is a single modular monolith (server-rendered, responsive web) on Azure App Service with one Azure Database for PostgreSQL, sign-in through Microsoft Entra ID (OIDC), and in-process scheduled jobs for auto-release and data retention. Azure is proposed because no hosting constraint exists and the identity provider is already Microsoft (ADR-001, blocked by AQ-001). PostgreSQL is chosen because its exclusion constraint makes double-booking impossible at database level (BRL-002), and no broker, Kubernetes or multi-region is needed for the stated load.

---

## 2. Architecture Drivers

| ID | Source | Quality-Attribute Scenario (source → stimulus → response → measure) | Design Impact |
|---|---|---|---|
| DR-01 | NFR-PERF-001 | 100 concurrent employees run room searches against the test environment → system returns results → p95 < 800 ms. Data volume and duration not given (Q-020). | Indexed availability query on (room, time range); one app + one DB is enough; load test TC-004 in test. |
| DR-02 | NFR-SEC-001, INT-001 | Unauthenticated browser requests any page or API → system redirects to Entra ID, returns no data → 100% of requests need a session; OIDC is the only sign-in. Entra error/timeout behaviour and value: Q-012 (blocking). | In-app OIDC (ADR-005); configurable timeout; no local login. |
| DR-03 | NFR-SEC-002, DoD-02 | An Employee sends a request on another employee's booking, or a room-admin action → system rejects with HTTP 403 → 100% of restricted actions checked server-side, with an automated test each. | Role check plus ownership check in every restricted use case; deny by default. |
| DR-04 | NFR-SEC-004, DoD-03 | A booking or room is created, changed, cancelled or deactivated → system writes an audit entry → user, timestamp, before/after in 100% of changes; kept ≥ 1 year. System actions and deletion date: Q-015. | Audit table written in the same transaction (ADR-008). |
| DR-05 | NFR-USA-001 | "User-friendly" booking screen → no target, no verification (Q-011). | ⚠ No number assumed. Mobile-first responsive UI (ADR-003). |
| DR-06 | BRL-002, AC-US002-05 | Two employees book the same room for overlapping times at the same instant → exactly one booking exists, the other is rejected → 0 overlapping active bookings, ever. Back-to-back and buffer: Q-009. | Database exclusion constraint (ADR-004, ADR-006). |
| DR-07 | BRL-004, FR-004, Q-002 | A Confirmed booking has no check-in 15 min after start → the system releases it and the room can be re-booked → release latency per Q-002 (≤ 1 or ≤ 5 min, not yet decided). | Time-based job (ADR-007, blocked by Q-002). |
| DR-08 | BRL-003, FR-003 | An employee cancels a booking → the system accepts up to 30 min before start (13:30 accepted, 13:31 rejected for 14:00) → exact to the minute. | Server (database) clock; one decision function. |
| DR-09 | DATA-001 | A booking record is older than 2 years → the system removes it → purge runs at least daily (⚠ Assumed, retention anchor and hard delete: Q-016). | Purge job (ADR-007). |
| DR-10 | BRL-005, FR-005 | An admin deactivates a room with future bookings → system rejects and shows the count; simultaneous booking and deactivation: Q-023. | Row lock plus count in one transaction (ADR-006). |
| DR-11 | BRL-001 | A booking longer than 3 hours (09:00–12:30) → rejected; exactly 3 h accepted. | Service validation; value is a named configuration (Q-014 option A assumed: fixed values). |
| DR-12 | FR-007, DATA-001 | An admin opens a room's daily view → system shows time, booker name, status. Name source unknown (Q-025, blocking). | ADR-009, blocked by Q-025. Adds personal data. |
| DR-13 | ACT-001/002, NFR-PERF-001 | 800 employees, 5 admins, 100 concurrent in the load test. | Checklist §A row 1 and 3 apply; no cluster. |
| DR-14 | Q-019 | No availability, backup/recovery (RPO/RTO) or encryption NFR exists. | ⚠ Assumed (Q-019): single region, single instance, platform PITR; encryption in transit and at rest by platform defaults. ADR-013. |
| DR-15 | Q-021 | No Constraints (CON) section: hosting platform and stack are not mandated. | ADR-001 and AQ-001, AQ-003. |
| DR-16 | Q-008 | No time zone, granularity, booking horizon. | ⚠ Assumed (Q-008): store UTC, evaluate rules and "date" in Asia/Bangkok. |
| DR-17 | FR-005 | Room name is required and unique. Case rules: Q-005. | Unique index. |
| DR-18 | ACT-001 | Employees use web and mobile web. | Responsive layout (ADR-003). |
| DR-19 | AQ-011 | `employee_id` source is not defined (E1001 in tests; Entra offers an object id). | ⚠ Assumed: stable Entra object id is the key. |

**Scale:** 800 employees (ACT-001), 5 admins (ACT-002), 100 concurrent users as the load-test condition (NFR-PERF-001). Data volume per year and request rate are not stated (Q-020, AQ-009). Q-020 proposes 50 rooms and 10,000 bookings as the load-test volume; sizing in COST-ESTIMATE uses the minimum database storage and is not sensitive to this.

---

## 3. Context (C4 Level 1)

```mermaid
flowchart LR
  emp([Employee ACT-001]) -->|HTTPS| sys[Meeting Room Booking System]
  adm([Facility Admin ACT-002]) -->|HTTPS| sys
  sys -->|"OIDC (INT-001)"| idp[Microsoft Entra ID]
```

---

## 4. Containers (C4 Level 2)

```mermaid
flowchart LR
  subgraph Internet_or_corporate_network["Internet / corporate network (untrusted)"]
    user([User browser])
  end
  subgraph Entra["Microsoft tenant (external, trusted IdP)"]
    idp[Entra ID]
  end
  subgraph Cloud["Azure subscription, Southeast Asia (trust boundary)"]
    subgraph App["App Service (one deployable)"]
      web[Web app: UI + use cases]
      job[Scheduled jobs: auto-release and purge]
    end
    db[("PostgreSQL: rooms, bookings, audit")]
    kv[[Key Vault]]
    mon[[Application Insights + Log Analytics]]
  end
  user -->|"HTTPS"| web
  user -->|"redirect for sign-in"| idp
  web -->|"OIDC code + PKCE, metadata/keys"| idp
  web -->|"TLS, managed identity"| db
  job -->|"TLS, restricted roles"| db
  web -.->|"managed identity"| kv
  web -.-> mon
  job -.-> mon
```

| Container | Technology | Responsibility | Serves (IDs) |
|---|---|---|---|
| Web app | Linux web app on App Service, modular monolith, server-rendered UI (language per AQ-003) | UI, use cases, authentication, authorization, audit writing | FR-001..005, FR-007, NFR-SEC-001/002/004, NFR-PERF-001 |
| Scheduled jobs | Hosted service in the same App Service, PostgreSQL advisory lock | Auto-release, retention purge, audit purge (disabled until Q-015) | FR-004, BRL-004, DATA-001, NFR-SEC-004 |
| Database | Azure Database for PostgreSQL Flexible Server | Rooms, bookings, audit, (conditional) user profile; overlap constraint | DATA-001, DATA-002, BRL-002, BRL-005, NFR-SEC-004 |
| Key Vault | Azure Key Vault (Standard) | Entra credentials, session keys | NFR-SEC-001 (client credentials), Q-018 |
| Monitoring | Application Insights (workspace-based) + Log Analytics | Request timings, job alerts, scrubbed logs | NFR-PERF-001, BRL-004 |
| Entra ID (external) | Microsoft Entra ID | Authentication, role claims | INT-001, NFR-SEC-001 |

---

## 5. Components

| Component (inside container) | Responsibility | Stories | Key Rules Enforced |
|---|---|---|---|
| Auth & Session (web) | OIDC sign-in, validation, session cookie, error page on failure | US-010 | NFR-SEC-001 |
| Authorization policy (web) | Role check and booking-ownership check used by every use case; deny by default | US-011 (and all stories via DoD-02) | NFR-SEC-002 |
| Room Search (web) | Availability query by date, time range, min capacity; excludes inactive rooms and overlapping bookings | US-001 | FR-001, BRL-002, NFR-PERF-001 |
| Booking (web) | Create, cancel, check-in; validate 3 h, cut-off, check-in window | US-002, US-003, US-004 | BRL-001, BRL-002, BRL-003, BRL-004 |
| Room Admin (web) | Create, edit, deactivate rooms; validation of attributes | US-007, US-008, US-009 | FR-005, BRL-005 |
| Admin Daily View (web) | List a room's bookings for a date (admin only) | US-014 | FR-007 |
| Audit Writer (web + jobs) | Writes an audit entry inside each business transaction | US-012 | NFR-SEC-004 |
| Release Job | Releases unattended bookings, writes audit as SYSTEM | US-005 | BRL-004 |
| Retention Job | Deletes bookings past retention; audit purge (disabled until Q-015) | US-013 | DATA-001 |
| Platform services (web + jobs) | Clock abstraction, configuration, log scrubbing, error mapping | all | DR-08, DR-16 |
| User Profile (web), ⚠ conditional on Q-025 option A | Stores display name from sign-in | US-014 | FR-007 |

US-006 (reminders) is deprecated (CR-001): no component.

---

## 6. Data Model

| Entity | Key Fields | Classification | Store | Encryption | Retention / Purge Mechanism | Source |
|---|---|---|---|---|---|---|
| Booking | id (PK), room_id (FK), employee_id, start_ts, end_ts (timestamptz), status, checked_in_at, created_at | Internal in SRS; holds personal data (employee_id), so Confidential – personal data is recommended (Q-016) | PostgreSQL | Platform encryption at rest and TLS in transit (platform default; no NFR: Q-019) | Retention Job deletes 2 years after the booking end (⚠ Assumed: end, hard delete: Q-016) | DATA-001 |
| Room | id (PK), name (unique), floor, capacity (1–50), equipment (subset of TV, whiteboard, video conference), active | Internal | PostgreSQL | As above | Indefinite (no purge) | DATA-002 |
| AuditEntry | id, entity_type, entity_id, user (id or "SYSTEM"), ts (database time), before, after | Contains personal data (employee_id, before/after); restricted | PostgreSQL, append-only | As above | Kept ≥ 1 year. Purge job exists but disabled until Q-015 (minimum or deletion date) | NFR-SEC-004 |
| UserProfile ⚠ conditional on Q-025 | user_id (= employee_id), display_name, last_sign_in | Personal data | PostgreSQL | As above | Follows Booking retention (⚠ Assumed, Q-016/Q-025) | FR-007 (Q-025) |

**Integrity rules enforced in the database:**
- Exclusion constraint: no two bookings with status Confirmed or Checked-in overlap in the same room, using the half-open range [start, end) (BRL-002, Q-009).
- Check: end_ts > start_ts. The 3-hour maximum (BRL-001) is validated in the service because it is a configurable value (Q-014).
- Unique index on room name (FR-005); capacity check 1–50; equipment limited to the allowed list.
- Foreign key Booking.room_id → Room.id.
- Audit table: the runtime role has INSERT and SELECT only; a trigger rejects UPDATE and DELETE.

---

## 7. Integrations

| INT | System | Protocol / Auth | Timeout | Retry | Failure Behaviour | Source / Q |
|---|---|---|---|---|---|---|
| INT-001 | Microsoft Entra ID | OIDC authorization code + PKCE, single-tenant app registration; signing keys and metadata over HTTPS, cached | Configurable for the sign-in and token calls; value awaits Q-012 (blocking) | None for the sign-in (the authorization code is single-use; the user retries). Metadata and key refresh may retry in the background | No session is created; user sees an error page with "Try again" (⚠ Assumed, Q-012 option A); no local fallback login (AC-US010-05). Existing sessions keep working | NFR-SEC-001, Q-012 |
| INT-002 (only if Q-025 = B) | Microsoft Graph | Application permission via managed identity | AQ pending | AQ pending | View shows the id instead of the name | Q-025, ADR-009 |

---

## 8. Key Flows

### 8.1 Book a room (US-002, concurrency BRL-002)
```mermaid
sequenceDiagram
  actor U as Employee
  participant W as Web app
  participant D as PostgreSQL
  U->>W: POST booking (room, start, end) with session cookie
  W->>W: authenticate session; booker = session user (never from request)
  W->>W: validate end > start, duration <= 3 h (BRL-001)
  W->>D: BEGIN; lock room row (shared); check room active
  W->>D: INSERT booking (status Confirmed)
  alt overlap with an active booking
    D-->>W: exclusion violation
    W->>D: ROLLBACK
    W-->>U: rejected, room already booked
  else free
    W->>D: INSERT audit entry (user, db time, before empty, after booking)
    D-->>W: COMMIT
    W-->>U: booking Confirmed
  end
```

### 8.2 Auto-release job (US-005, BRL-004, Q-002)
```mermaid
sequenceDiagram
  participant J as Release job (any instance)
  participant D as PostgreSQL
  loop every 30 s (assumed until Q-002)
    J->>D: pg_try_advisory_lock
    alt lock acquired
      J->>D: BEGIN
      J->>D: UPDATE bookings SET status = Released WHERE status = Confirmed AND no check-in AND now past start + 15 min
      J->>D: INSERT audit entry per row (user SYSTEM)
      J->>D: COMMIT, release lock
    else another instance holds the lock
      J->>J: skip this run
    end
  end
```

### 8.3 Deactivate a room (US-009, BRL-005, Q-023)
```mermaid
sequenceDiagram
  actor A as Facility Admin
  participant W as Web app
  participant D as PostgreSQL
  A->>W: POST deactivate room
  W->>W: check Facility Admin role (403 otherwise)
  W->>D: BEGIN; lock room row (exclusive)
  W->>D: count Confirmed and Checked-in bookings starting in the future
  alt count > 0
    W->>D: ROLLBACK
    W-->>A: rejected, "n future bookings"
  else none
    W->>D: set active = false; INSERT audit entry
    D-->>W: COMMIT
    W-->>A: room deactivated
  end
```

### 8.4 Retention purge (US-013, DATA-001)
```mermaid
sequenceDiagram
  participant J as Retention job
  participant D as PostgreSQL
  J->>D: pg_try_advisory_lock
  J->>D: DELETE bookings older than retention (set-based, batched)
  J->>D: INSERT audit entry per batch (user SYSTEM) ⚠ Assumed Q-015
  J->>D: release lock
```

### 8.5 Sign-in (US-010, INT-001)
```mermaid
sequenceDiagram
  actor U as User
  participant W as Web app
  participant E as Entra ID
  U->>W: GET protected page (no session)
  W-->>U: redirect to Entra ID (state, nonce, PKCE)
  U->>E: sign in
  E-->>U: redirect with authorization code
  U->>W: callback with code
  W->>E: token request
  alt valid response
    E-->>W: ID token
    W->>W: validate issuer, audience, signature, expiry, nonce; read roles
    W-->>U: session cookie, search page
  else error or timeout (Q-012)
    W-->>U: error page with Try again; no session
  end
```

---

## 9. Deployment View

| Environment | Purpose | Resources | Data | Access |
|---|---|---|---|---|
| dev | Integration of the delivery team's work; runs against an Entra test tenant | Small App Service plan, small PostgreSQL, Key Vault; shared Log Analytics workspace | Synthetic | Delivery team |
| test/UAT | Automated tests, load test (TC-004), UAT | Same shape as prod, smaller sizes | Synthetic / masked | Delivery team + customer testers |
| prod | Live service | App Service plan (Always On), PostgreSQL, Key Vault, Application Insights | Real | Restricted: deploy via pipeline approval only |

**Network & secrets:** ⚠ Assumed (AQ-004): the app has a public HTTPS endpoint protected by Entra sign-in. If the customer wants corporate-network-only access, add access restrictions or private endpoints. The database is reached through private access (VNet integration) where the chosen tiers support it, and is not exposed to the internet (private DNS lines are TBV in COST-ESTIMATE; verify SKU support). Secrets live only in Key Vault (one per environment), read through managed identity; no secrets in the repository or pipeline (ADR-011). Each environment has its own Entra app registration (AQ-008). Who may deploy to prod: the pipeline service connection after a manual approval (ADR-012). Time and Always On are required for the jobs (ADR-007).

---

## 10. Cross-Cutting Concerns

| Concern | Approach | Requirement / DoD |
|---|---|---|
| Authentication | Entra ID OIDC (code + PKCE) only; HTTP-only Secure SameSite session cookie; all routes require a session; no local accounts | NFR-SEC-001, DoD-01, TC-034..038 |
| Authorization (role + ownership) | One policy component; Facility Admin from the app-role claim (⚠ Assumed, Q-013); bookings always filtered by session user; booker never taken from request body; deny by default | NFR-SEC-002, DoD-02, TC-010/014/019/027/029/033/039..041/064 |
| Audit | Append-only table, same transaction, db timestamp, user or SYSTEM; read access limited (reader role: Q-015) | NFR-SEC-004, DoD-03, TC-042..046 |
| Logging & monitoring | Structured, scrubbed logs (no names, no employee ids, no bodies); Application Insights; alerts on job failure, error rate, sign-in failures | NFR-PERF-001; AQ-006, AQ-010 (no NFR yet) |
| Error handling | Constraint violations mapped to business messages (room already booked, N future bookings); generic message for unexpected errors; no stack traces to users | AC-US002-04/05, AC-US009-02; AQ-006 |
| Configuration & secrets | Key Vault + managed identity; business parameters (3 h, 30 min, 15 min) as named configuration with one default each | ADR-011, Q-014, Q-018 |
| Time zone & clock | Store UTC; rules and "selected date" evaluated in Asia/Bangkok (⚠ Assumed, Q-008); the database clock is the single time source; clock abstraction for tests | BRL-003, BRL-004, Q-008 |

---

## 11. NFR → Design Traceability

| NFR | Target | Tactic | Implemented By | Verified By |
|---|---|---|---|---|
| NFR-PERF-001 | p95 < 800 ms at 100 concurrent users (search) | Indexed availability query; connection pool sized to the plan; Application Insights to measure | Room Search, Database | TC-004 / AC-US001-04 (data volume Q-020) |
| NFR-SEC-001 | Entra ID (OIDC) SSO | In-app OIDC with code + PKCE; sessions in cookies; no local login | Auth & Session | TC-034, TC-035, TC-038, DoD-01; TC-036/037 Blocked (Q-012) |
| NFR-SEC-002 | Role-based; own bookings only | Server-side role and ownership checks, deny by default | Authorization policy, all use cases | DoD-02, TC-010, 014, 019, 027, 029, 033, 039..041, 064 |
| NFR-SEC-004 | user, timestamp, before/after; 1 year | Append-only audit in same transaction; restricted DB role | Audit Writer, Database | DoD-03, TC-042..046 |
| NFR-USA-001 | No target (Q-011) | Responsive server-rendered UI only; no number assumed | UI | None possible until Q-011 |
| (none stated) Availability, backup, encryption — Q-019 | Not stated | ⚠ Assumed: platform PITR, single region; platform encryption at rest and TLS | Database, App Service | None until Q-019; restore test in test env (ADR-013) |

---

## 12. Decisions

| ADR | Decision | Status |
|---|---|---|
| ADR-001 | Hosting platform: Azure, Southeast Asia | Proposed — blocked by AQ-001 |
| ADR-002 | Compute and application architecture: modular monolith on App Service | Proposed |
| ADR-003 | Front end: server-rendered responsive web | Proposed |
| ADR-004 | Primary data store: PostgreSQL Flexible Server | Proposed |
| ADR-005 | Identity and access: in-app OIDC, cookie session, Entra app roles | Proposed |
| ADR-006 | Concurrency control: DB constraint plus row lock | Proposed |
| ADR-007 | Background jobs: in-app hosted jobs with advisory lock | Proposed — blocked by Q-002 |
| ADR-008 | Audit storage: append-only table in main DB | Proposed |
| ADR-009 | Booker name source (FR-007) | Proposed — blocked by Q-025 |
| ADR-010 | Observability: Application Insights + Log Analytics | Proposed |
| ADR-011 | Secrets and configuration: Key Vault + managed identity | Proposed |
| ADR-012 | CI/CD and environments: dev, test, prod with approval gate | Proposed |
| ADR-013 | Backup and recovery: platform PITR, single region | Proposed |

---

## 13. Deliberately Not Included

| Item | Why Not |
|---|---|
| Kubernetes / AKS, microservices, service mesh | One domain, 800 users, 100 concurrent (checklist §A); no driver ID. |
| Message broker / queue / event streaming | Only synchronous calls and two periodic jobs (checklist §A rows 4 and 5). |
| Azure Functions or workflow engine | In-app job with a lock is enough (ADR-007). |
| Cache (Redis) | p95 < 800 ms at 100 users is expected from an indexed query; add only if TC-004 fails. |
| API gateway, WAF, Front Door, CDN | No driver; the audience is employees signing in with Entra. Revisit with AQ-004. |
| Multi-region, zone redundancy, geo-backup | No availability or RPO/RTO NFR (Q-019, ADR-013). |
| Notification service (e-mail, Teams) | FR-006 reminders deprecated (CR-001). |
| Separate audit store / WORM | NFR-SEC-004 asks for logging only (AQ-005, ADR-008). |
| Policy / configuration UI for limits | Q-014 option A assumed: fixed values. |
| Reporting / BI for BO-001, BO-002 | No RPT in the SRS (Q-022). FR-007 is a list, not a report. |
| Local username/password login | Forbidden by NFR-SEC-001 (AC-US010-05). |
| Separate front-end SPA, native apps | No driver; native apps out of scope (§1.3). |
| Microsoft Graph integration | Only if Q-025 = B (ADR-009). |

---

## 14. Architecture Questions

| AQ-ID | Question | Why It Matters | Options | Blocking? | Status |
|---|---|---|---|---|---|
| AQ-001 | Does the customer mandate a hosting platform, cloud or tenant (Azure, AWS, on-prem), or have an enterprise landing zone? | No CON exists (Q-021). The platform changes ADR-001, 004, 007, 010–013 and the cost estimate. | A) No mandate: Azure as proposed. B) Azure with landing-zone rules. C) AWS. D) On-prem. | Y (ADR-001) | Open |
| AQ-002 | Which region and data-residency rule applies to personal data (PDPA)? | DATA-001 holds employee_id, and FR-007 adds names. Region affects price and compliance. | A) Southeast Asia (⚠ Assumed). B) A Thailand region if available and mandated. C) Another. | N | Open |
| AQ-003 | Is a language/framework, source-control and pipeline tool mandated or preferred by the delivery team or the customer's IT? | No CON on stack (Q-021); affects ADR-002, 012, and delivery effort. | A) Delivery team chooses. B) Customer mandates. | N | Open |
| AQ-004 | Is the system reachable from the internet, or only from the corporate network/VPN? | Network design, exposure to attack (T-022), possible private endpoints and cost. | A) Public HTTPS with Entra sign-in (⚠ Assumed). B) Corporate network only. | N | Open |
| AQ-005 | Should the audit log be tamper-evident against administrators? Recommend a new NFR-SEC (for example "audit entries cannot be altered by the application, and changes by administrators are detectable"). | NFR-SEC-004 asks only for logging. Threat T-006. | A) No (current design). B) Hash chain or WORM export. | N | Open |
| AQ-006 | Recommend new data-protection NFRs: no personal data (names, employee ids) in logs or error messages; encryption at rest and in transit; who may read logs. | Threats T-018, T-019, T-020, T-021; Q-019 covers encryption partly. | A) Adopt. B) Not needed. | N | Open |
| AQ-007 | Recommend an application-security baseline NFR: session lifetime and idle timeout, logout, CSRF protection, rate limiting, input handling, role-revocation lag. | Threats T-002, T-003, T-004, T-005, T-011, T-022, T-027. Values are not in the SRS. | A) Adopt with values from the customer. B) Platform defaults only. | N | Open |
| AQ-008 | Who owns the Entra tenant, app registrations (dev/test/prod) and a test tenant with test users E1001, E2002, A001? Can certificate or federated credentials be used instead of a client secret? | TC-034 needs a test tenant; ADR-005, ADR-011, ADR-012. | A) Customer IT provides. B) Delivery team creates in a test tenant. | N | Open |
| AQ-009 | What are the expected peak requests per second and bookings per day (for example the start-of-day rush) and growth? | Sizing beyond the 100-user load test; Q-020 asks only data volume. | Customer states, or accept the Q-020 proposal. | N | Open |
| AQ-010 | Who operates the system, receives alerts and approves production deployments, and what are the support hours? | One operator is assumed; alert routing (ADR-010), job-failure response (ADR-007), approval gate (ADR-012). | Named person or team. | N | Open |
| AQ-011 | Which Entra attribute is the booking's employee_id (object id, UPN, or employee number such as E1001)? | DATA-001 key, ownership checks, audit user, PDPA mapping. | A) Entra object id (⚠ Assumed). B) Employee number claim. | N | Open |

Existing blocking questions that affect this design: Q-002 (ADR-007), Q-012 (INT-001 values), Q-025 (ADR-009), Q-011 (no design change; NFR-USA-001 unverifiable).
