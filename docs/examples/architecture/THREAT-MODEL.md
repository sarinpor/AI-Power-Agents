# Threat Model — Meeting Room Booking (PRJ-DEMO)

| Field | Value |
|---|---|
| Method | STRIDE per element and per boundary-crossing data flow |
| Based on | ARCHITECTURE.md v0.1, container diagram §4 |
| Date | 2026-11-30 |

## 1. Assets

| Asset | Classification | Why It Matters |
|---|---|---|
| Booking records (DATA-001) | Personal data (employee_id); SRS says Internal (Q-016) | Who booked what and when; PDPA; integrity drives business rules |
| Room records (DATA-002) | Internal | Wrong data misleads employees |
| Audit entries | Restricted, contains personal data | Evidence for disputes (NFR-SEC-004) |
| User profile / booker name (if Q-025 = A) | Personal data | Shown to admins (FR-007) |
| Sessions and Entra tokens | Secret | Impersonation |
| Entra client credential, session keys, DB credentials | Secret | Full access to identity or data |
| Admin role | Privilege | Controls rooms and the daily view |
| Application logs and telemetry | Internal; must not hold personal data | Easy leak path |
| Deployment pipeline and its credentials | Secret | Path to production |

## 2. Trust Boundaries & Data Flows

Boundaries: TB-1 browser ↔ application (internet or corporate network); TB-2 application ↔ Entra ID (external); TB-3 application ↔ database and Key Vault (cloud, inside the subscription); TB-4 application → monitoring; TB-5 pipeline → production.

| Flow | From → To | Crosses Boundary | Data |
|---|---|---|---|
| F-01 | Browser → Web app | TB-1 | Requests, session cookie, form data (booking, room, check-in) |
| F-02 | Browser ↔ Entra ID | TB-2 | Sign-in redirect, authorization code |
| F-03 | Web app ↔ Entra ID | TB-2 | Token request, ID token, signing keys |
| F-04 | Web app → Database | TB-3 | SQL: bookings, rooms, audit |
| F-05 | Jobs → Database | TB-3 | SQL: release, purge, audit |
| F-06 | Web app → Key Vault | TB-3 | Secrets and keys by managed identity |
| F-07 | Web app / Jobs → Monitoring | TB-4 | Logs, metrics, traces |
| F-08 | Pipeline → App Service and Database | TB-5 | Artifact, configuration, schema migrations |
| F-09 | Web app → Browser | TB-1 | Pages with booking data, names (admin view), error messages |

## 3. Threats

| T-ID | Element / Flow | STRIDE | Threat | Mitigation (Component + Control) | Covered By | Residual Risk |
|---|---|---|---|---|---|---|
| T-001 | F-02, F-03 | S | Forged or replayed ID token, wrong tenant or issuer | Auth & Session: validate issuer, audience, signature, expiry, nonce, state; PKCE; single-tenant registration | NFR-SEC-001, DoD-01, TC-034, TC-035, TC-038 | Low |
| T-002 | F-01 | S | Session cookie theft or fixation | Auth & Session: HTTP-only, Secure, SameSite cookie; new session id at login; TLS only | **Not covered → AQ-007** (NFR-SEC-001 covers sign-in only) | Med |
| T-003 | F-02, F-03 | S | A guest or non-employee account in the tenant signs in and is treated as an Employee | Auth: single tenant, reject guests unless allowed; optional "assignment required" on the enterprise app | **Not covered → Q-013** (guests open); AQ-007 | Med |
| T-004 | F-09 | S | Open redirect after sign-in sends the user to a fake page | Auth: allow-list of return URLs | **Not covered → AQ-007** | Low |
| T-005 | F-01 | T | Request forgery on state-changing endpoints (CSRF) | Web app: anti-forgery tokens plus SameSite cookies | **Not covered → AQ-007** | Low |
| T-006 | F-04, Audit | T | Audit entries altered or deleted | Audit Writer: INSERT-only runtime role, trigger blocks UPDATE/DELETE, separate retention role; DB admin remains | NFR-SEC-004 asks for logging only: **Not covered → AQ-005** | Med |
| T-007 | F-01 | T | Booker, times or status tampered in the request (book as another employee, skip BRL-001) | Booking: booker taken from session; server validates all rules | NFR-SEC-002, AC-US002-02/06, TC-006, TC-010 | Low |
| T-008 | F-04 | T | Double booking via simultaneous requests | Database exclusion constraint (ADR-006) | BRL-002, AC-US002-05, TC-009 | Low |
| T-009 | F-04 | T | Room deactivated while a booking is created at the same moment | Row lock plus count in one transaction | BRL-005, TC-031; edge case open in Q-023 | Low |
| T-010 | F-01 | T | Cancellation after the cut-off by manipulating time or time zone | Server/database clock; one decision function | BRL-003, AC-US003-02/05, TC-012, TC-049 | Low |
| T-011 | F-01, F-04 | T | SQL or other injection through inputs (room name, search) | Parameterized queries; input validation (name, capacity, equipment list) | AC-US007-03..08, TC-050..055; no explicit security NFR → **AQ-007** | Low |
| T-012 | F-08 | T | Tampered build or configuration deployed to production | Pipeline: protected branch, approval gate, same artifact promoted, least-privilege service connection | **Not covered → AQ-003, AQ-010** | Low |
| T-013 | F-01, F-04 | R | A user denies booking or cancelling | Audit entry with verified user, db timestamp, before/after | NFR-SEC-004, DoD-03, TC-042..044 | Low |
| T-014 | F-05 | R | Automatic release or purge cannot be attributed | Audit entries with user "SYSTEM" | Q-015 (⚠ Assumed), AC-US012-05, TC-046 | Low |
| T-015 | F-01, F-04 | R | Wrong timestamps (client clock, unsynchronised servers) | Database time for audit and rules | AC-US012-01, TC-042 | Low |
| T-016 | F-01 | I | BOLA / IDOR: an employee cancels or checks in to another employee's booking by id | Authorization policy: data access always filtered by session user; 403 otherwise | NFR-SEC-002, DoD-02, AC-US003-04, AC-US004-05 (⚠ Assumed Q-003), AC-US011-03, TC-014, TC-019, TC-041 | Low |
| T-017 | F-01, F-09 | I | An employee sees other employees' bookings or names, via search results or the daily view | Search returns room availability only; daily view admin-only | AC-US014-04, TC-064; employee visibility of names open in Q-013 | Low |
| T-018 | F-09, F-04 | I | Booker names and employee ids shown or stored without a classification and legal basis (FR-007, DATA-001) | Admin-only view; field minimisation; classification per Q-016; profile table only if Q-025 = A | **Not covered → AQ-006** (also Q-016, Q-025) | Med |
| T-019 | F-07 | I | Personal data (names, employee ids, request bodies) in logs and telemetry; broad read access to the workspace | Log scrubbing filter; role-based access to the workspace; no bodies logged | **Not covered → AQ-006** | Med |
| T-020 | F-09 | I | Error pages leak stack traces or SQL | Generic error pages; details only in logs | **Not covered → AQ-006** | Low |
| T-021 | F-04, F-06 | I | Data or secrets exposed at rest or in transit; secrets in code | Platform encryption at rest, TLS, Key Vault with managed identity | **Not covered → Q-019** (encryption NFR open), Q-018 (NFR-SEC-003 gap) | Low |
| T-022 | F-01 | D | A user or bot floods search or booking endpoints | Rate limiting per user, pagination and query limits, plan scale cap | NFR-PERF-001 covers load only: **Not covered → AQ-007**; exposure depends on AQ-004 | Med |
| T-023 | F-05 | D | Release or purge job fails, stalls or runs twice, leaving rooms blocked | Advisory lock, idempotent statements, alert when a run is missed | BRL-004, TC-020, TC-022 (Blocked Q-002) | Low |
| T-024 | F-03 | D | Entra ID is slow or down: nobody can sign in | Configurable timeout, error page, existing sessions continue, no fallback login | AC-US010-03/04 Blocked (Q-012): behaviour not yet verifiable | Med |
| T-025 | F-04 | D | Connection exhaustion at 100 concurrent users | Pool sized to the plan; load test | NFR-PERF-001, TC-004 | Low |
| T-026 | F-01 | E | An employee performs room administration or opens the daily view | Role check on every endpoint, deny by default | NFR-SEC-002, DoD-02, TC-027, 029, 033, 039, 064 | Low |
| T-027 | F-02, F-03 | E | Stale or tampered admin role: an ex-admin keeps access until the session ends, or a role claim is accepted unverified | Roles read only from validated tokens at sign-in; session lifetime limited; short revocation lag | Q-013 (role source open); lifetime **Not covered → AQ-007** | Med |
| T-028 | F-04 | E | The application database account can alter schema or audit data | Separate roles: runtime (DML only, no audit changes), migration (pipeline only), retention | **Not covered → AQ-005** | Low |
| T-029 | F-08 | E | Pipeline credentials give broad rights to production | Dedicated service connection with least privilege; approval gate; secrets from Key Vault | **Not covered → AQ-003, AQ-010** | Low |

## 4. Medium / High Residual Risks

| T-ID | Risk | Recommended Action | Owner |
|---|---|---|---|
| T-002 | Session theft or fixation; no session-handling requirement | Adopt AQ-007 (lifetime, idle timeout, logout) | SA / Customer |
| T-003 | Guest or non-employee accounts treated as Employees | Answer Q-013 (guests excluded; app assignment required) | SA / Customer |
| T-006 | Audit log alterable by a privileged administrator | Decide AQ-005 (tamper-evidence NFR) | SA / Customer |
| T-018 | Booker names and employee ids without classification or legal basis | Answer Q-016, Q-025; adopt AQ-006 | SA / Customer |
| T-019 | Personal data in logs and telemetry | Adopt AQ-006; verify with a log inspection test | SA |
| T-022 | Endpoint flooding; no rate-limit requirement; exposure unknown | Answer AQ-004; adopt AQ-007 | SA / Customer |
| T-024 | Entra outage or timeout behaviour is unspecified and unverified | Answer Q-012 (blocking) | SA / Customer |
| T-027 | Revoked or stale admin role stays valid for the session | Answer Q-013; set session lifetime in AQ-007 | SA / Customer |
