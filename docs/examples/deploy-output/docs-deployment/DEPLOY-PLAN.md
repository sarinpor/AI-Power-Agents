# Deployment Plan — Meeting Room Booking (PRJ-DEMO)

| Field | Value |
|---|---|
| Based on | SRS v0.4 (Approved, 2026-11-30, CR-001); ARCHITECTURE v0.1 (status Proposed, no ADR Accepted); latest verification: **FAIL**, 2026-11-30, `docs/verification/VERIFY-feature-US-002-US-003-book-and-cancel-2026-11-30.md`, range ends at commit `beb4eda` of branch `feature/US-002-US-003-book-and-cancel` (this folder has no Git history, so the commit cannot be confirmed) |
| Version | 0.1 |
| Prepared by | AI-assisted (Claude) — reviewed by SA: *pending* |
| Date | 2026-11-30 |

## 1. Release-Readiness Verdict

**NOT READY** — 11 of the 12 criteria are not met. The most important: the only verification report is FAIL and covers 2 of 13 active stories; the repository holds a domain module with no web layer, no sign-in, no database access and no scheduled job, so there is nothing to deploy yet; every ADR is `Proposed`.

| # | Criterion (checklist §E) | Met? | Evidence / What closes it | Owner |
|---|---|---|---|---|
| 1 | Verification PASS for this commit | **No** | Latest report is **FAIL** (BRL-001 = 4 h instead of 3 h, BRL-003 = 15 min instead of 30, no owner check on cancel, deprecated reminders still run, AC-US002-05 untested). It covers US-002 and US-003 only (11 of 64 ACs). `npm test` re-run here: 14 tests, 13 pass, 1 fail (TC-012). No commit can be named (no Git repository in this folder). Closes: fix report actions 1–9, then re-run `/verify-against-requirements` for every story on the release commit and keep the report where the pipeline can read it (AQ-013) | Engineer, SA |
| 2 | SRS `Approved`, backlog from that version | Yes | SRS v0.4 Approved 2026-11-30; `traceability.csv` has `srs_version` 0.4. Open point: STORIES.md "Reviewed by (SA)" is still *pending until signed* (report action 14) | SA |
| 3 | Every ADR the deployment depends on is `Accepted` | **No** | ADR-001 … ADR-013 are `Proposed`; ADR-001 blocked by AQ-001, ADR-007 by Q-002, ADR-009 by Q-025. New ADR-014, -015, -016 are `Proposed`. Closes: SA/customer decisions | SA, Customer |
| 4 | No open blocking question affecting the release | **No** | Blocking: Q-002, Q-012, Q-025, Q-011, AQ-001, and new AQ-012, AQ-013, AQ-014, AQ-015, AQ-018 (section 14) | SA, Customer |
| 5 | All manual prerequisites done and confirmed | **No** | None of P-01 … P-16 (section 8) is done or confirmed | see section 8 |
| 6 | All pipeline gates exist, are enabled and passed on this commit, with evidence | **No** | The pipeline has never run. Four steps are documented but disabled (migration, integration tests, load test TC-004, restore test). Run against today's repository, the gate logic fails on: missing `package-lock.json`, one untagged test, deprecated tag TC-024, nine missing authorization TCs (TC-014, 019, 027, 029, 033, 039, 040, 041, 064), no `start` script | Engineer |
| 7 | Restore test and rollback exercised in test, with evidence | **No** | Nothing is deployed. In addition, test (Basic B1) has no slot, so the prod rollback by slot swap cannot be rehearsed there (AQ-015) | Engineer, Operator |
| 8 | Pin-before-first-run list is empty | **No** | Section 11 lists 17 items | Engineer |
| 9 | IaC validated by tools that actually ran | **No** | Terraform, tflint, checkov, actionlint, shellcheck and psql are not installed. Only local script checks ran (section 12). `az` is installed but was not used | Engineer |
| 10 | Customer UAT sign-off recorded | **No** | None; no environment exists | Customer (Facility Manager, Example Co.) |
| 11 | Prod approver group and on-call/operator contacts named | **No** | Not named (AQ-010) | Customer, SA |
| 12 | Budget alert and cost guardrails in place | **No** | Budget module written (`infra/modules/budget`), not deployed or confirmed. Four TBV cost lines are outside the figures | Cloud admin |

## 2. Summary

The architecture proposes one modular monolith on Azure App Service with one PostgreSQL Flexible Server, Key Vault and Application Insights in three environments (dev, test, prod) in Southeast Asia. This plan builds that as Terraform (`infra/`), a GitHub Actions pipeline (`.github/workflows/`) that builds one zip artifact per commit and promotes it dev → test → prod, a rollback workflow, this plan and `RUNBOOK.md`. Nothing was deployed, planned or validated against a cloud.

**Everything is PROVISIONAL**: every ADR is `Proposed` (section 13). The IaC tool, pipeline tool and artifact store were not decided by the architecture; ADR-014, -015 and -016 propose Terraform, GitHub Actions and the pipeline's artifact store. The stack (Node.js 22) was detected from the repository and is assumed (AQ-003). **The SA's statement that the build "passed through verification" does not match the record**: the report says FAIL, covers 2 of 13 stories, and the repository has no HTTP layer, authentication, database access, audit store or jobs, so the pipeline's package step stops (no `start` script) and the smoke test has no application to call (AQ-012).

## 3. Deployment Drivers

| ID | Source | Requirement on the delivery setup | Where Addressed |
|---|---|---|---|
| DD-01 | NFR-SEC-001, DoD-01, DR-02, TC-035 | Unauthenticated request is redirected to Entra ID and returns no data | `.github/scripts/smoke.sh` after every deployment; Entra app registration is manual (P-04) |
| DD-02 | NFR-SEC-002, DoD-02, T-016, T-026 | Authorization tests are a blocking gate | `pipeline.yml` job `build`: authorization test list (TC-010, 014, 019, 027, 029, 033, 039–041, 064) must exist and `npm test` must pass |
| DD-03 | NFR-SEC-004, DoD-03, T-006, T-028, ADR-008 | Runtime role cannot update or delete audit rows; separate migration and retention roles | `infra/db/01-roles.sql`, check in `infra/db/02-verify-roles.sql` (test environment). The audit trigger is part of the application migration (not in the repository: AQ-014) |
| DD-04 | NFR-PERF-001, DR-01, TC-004, Q-020 | Load test (100 users, p95 < 800 ms) in **test**, never prod | `pipeline.yml` job `load-test` (**disabled**: no tool or script, data volume open) |
| DD-05 | ADR-013, DR-14, Q-019 | Platform PITR, single region; restore test in test | `modules/database` (`backup_retention_days`, no geo-redundancy); restore drill in runbook §8; job `restore-test` (**disabled**, manual) |
| DD-06 | T-012, ADR-012 | Tampered build: protected branch, required review, SBOM, pinned dependencies, approval gate, same artifact | Artifact `app-<sha>` with checksum and SBOM in `build`; job `approve-prod`; P-09 (branch rules) |
| DD-07 | T-021, Q-018 | No secret in repo or logs | `secret-scan` job; Key Vault without values; no database password (password authentication off); log scrubbing is an application task (AQ-018) |
| DD-08 | T-029, Rule 6 | One identity per purpose per environment, federated | `modules/identity` (runtime, migration, deploy); infra identity manual (P-03); no stored keys |
| DD-09 | BRL-001 (SRS v0.4) | Maximum booking 3 h | `BOOKING_MAX_DURATION_MINUTES = 180` (section 6) |
| DD-10 | BRL-003 (SRS v0.4) | Cancellation closes 30 min before start | `CANCELLATION_CUTOFF_MINUTES = 30` |
| DD-11 | BRL-004, DR-07, Q-002 | Release 15 min after start; job interval 30 s assumed | `CHECKIN_RELEASE_AFTER_START_MINUTES = 15`, `RELEASE_JOB_INTERVAL_SECONDS = 30`, job-missed alert |
| DD-12 | DATA-001, DR-09, Q-016 | Bookings removed after 2 years | `BOOKING_RETENTION_MONTHS = 24`; `RETENTION_PURGE_ENABLED` on in dev/test, **off in prod** (AQ-016) |
| DD-13 | NFR-SEC-004, Q-015 | Audit kept at least 1 year; no deletion date known | `AUDIT_MIN_RETENTION_DAYS = 365`; `AUDIT_PURGE_ENABLED = false` everywhere |
| DD-14 | ADR-007, DR-07 | In-app jobs need Always On | `always_on = true` in all three tfvars; tier support to be verified (section 4) |
| DD-15 | ADR-010, T-023, T-024, T-025 | Alerts: job missed, failed requests, sign-in failures, DB connection failures; recipients are parameters | `modules/monitoring`, `modules/database`; recipients AQ-010 |
| DD-16 | COST-ESTIMATE section 3 | Budget alert tied to the estimate | `modules/budget`: prod 150.90, test 36.84, dev 36.84 (Expected case) |
| DD-17 | DR-16, Q-008 | Store UTC, evaluate rules in Asia/Bangkok | `BUSINESS_TIME_ZONE = Asia/Bangkok` (assumed) |
| DD-18 | ADR-004, ADR-006, DR-06, TC-009 | `btree_gist` extension for the exclusion constraint | `azure.extensions` server parameter and `CREATE EXTENSION` in `01-roles.sql`. No concurrency test exists (report finding 6) |
| DD-19 | AQ-004 | Public HTTPS endpoint with Entra sign-in (assumed); database private | `public_network_access_enabled = true`; database public access off, VNet and private DNS zone |
| DD-20 | T-019, AQ-006 | No personal data in logs | HTTP access logs not enabled in diagnostics; scrubbing and a log-inspection test are application tasks (AQ-018) |
| DD-21 | T-002, T-003, T-005, T-022, T-027 (AQ-007, Q-013) | Session, CSRF, rate limiting, guest accounts, role revocation | **No control provided here**: architecture marks them "not covered"; they need requirements first (AQ-007) |

## 4. Environments

| Environment | Purpose | Tier / Size | Data Rule | Access | Deployed By | Rollback Method |
|---|---|---|---|---|---|---|
| dev | Integration of the team's work; Entra test tenant | App Service Basic B1; PostgreSQL B_Standard_B1ms, 32 GB | Synthetic only | Delivery team | Pipeline, identity `id-prj-demo-dev-deploy` (after push to main, no approval) | Redeploy the previous artifact by SHA (rollback workflow, jobs paused first). No slot |
| test | Automated tests, load test TC-004, restore test, UAT | App Service Basic B1; PostgreSQL B_Standard_B1ms, 32 GB (see AQ-015: ARCHITECTURE says "same shape as prod") | Synthetic only (AQ-020: ARCHITECTURE section 9 also says "masked") | Delivery team, customer testers | Pipeline, identity `id-prj-demo-test-deploy` | Redeploy by SHA, jobs paused first. No slot |
| prod | Live service | App Service Premium v3 P0v3 with `staging` slot; PostgreSQL B_Standard_B2s, 32 GB; delete locks; Key Vault purge protection | Real | Deploy via pipeline after the named approval only | Pipeline, identity `id-prj-demo-prod-deploy`, after `prod-approval` | Swap the slot back (or redeploy by SHA); jobs are slot-sticky |

Resource names above assume the naming `<type>-<project_code>-<env><suffix>` from `infra/main.tf`.

**Tier capabilities checked** (nothing here was verified against provider documentation in this session; the only sourced fact is COST-ESTIMATE S-04):

| Environment | Always On | Slots | Private networking | Backup retention | Supported? (source) |
|---|---|---|---|---|---|
| dev, test (Basic B1) | Believed yes | Believed **no** | VNet integration believed yes | 7 days assumed | **Unverified** (general knowledge; no document available). Slot absence is the reason rollback differs |
| prod (P0v3) | Yes | Yes | VNet integration believed yes | 7 days assumed | Always On, slots: COST-ESTIMATE S-04. Others unverified |
| PostgreSQL B_Standard_B1ms / B2s | n/a | n/a | Private access believed yes on burstable | 7 days assumed (ADR-013, Q-019) | Unverified; ARCHITECTURE section 9 also says "verify SKU support" |

**Inconsistencies found between architecture documents:**

| # | Documents | Inconsistency | Reading taken | AQ |
|---|---|---|---|---|
| 1 | ARCHITECTURE §9 (test "same shape as prod, smaller sizes") vs COST-ESTIMATE S-04 (test B1, prod P0v3) | Test has no slot, so the prod slot rollback cannot be rehearsed in test | Cost estimate sizes used; rollback differs per tier | AQ-015 |
| 2 | ARCHITECTURE §9 (test data "Synthetic / masked") vs ADR-012 and ARCHITECTURE §9 dev ("synthetic only") | Masked production data in test | Stricter: synthetic only; no prod data copied down without an approved masking process (checklist B) | AQ-020 |
| 3 | ADR-010, ARCHITECTURE §9, COST-ESTIMATE S-05 (one workspace shared by all environments) vs T-019 (restrict who reads logs) | Prod logs readable with dev logs | Safer: one workspace per environment; cost effect unassessed | AQ-017 |
| 4 | ARCHITECTURE §8.4 / ADR-007 (purge at least daily) vs Q-016 (hard delete only assumed, irreversible) and DATA-001 (nothing is 2 years old at go-live) | Irreversible deletion on an unconfirmed rule | Safer: prod purge flag off until Q-016 answered | AQ-016 |
| 5 | ADR-012 (migration from the pipeline) vs ARCHITECTURE §9 (database private, not on the internet) | A hosted runner cannot reach a private database | Private database kept; migration step disabled | AQ-014 |
| 6 | COST-ESTIMATE (Application Insights only on the prod line) vs ADR-010 / DR-01 (TC-004 timings in test) | Application Insights needed in test | Created in every environment | AQ-017 |

## 5. Pipeline and Gates

```mermaid
flowchart LR
  build --> scans[secret / dependency / static / IaC scans]
  scans --> deploy_dev --> integ_dev["integration tests (disabled)"]
  deploy_dev --> deploy_test --> load["load test, restore test (disabled)"]
  deploy_test --> verify[verification-gate PASS for this SHA] --> approve[approve-prod named group] --> deploy_prod[deploy to staging slot, smoke, swap, smoke, swap back on failure]
```

Workflows: `pipeline.yml` (build, gates, promotion), `deploy-environment.yml` (one environment, called by the others), `rollback.yml`, `infra.yml` (Terraform: static on pull request; plan and apply by manual dispatch). Helper scripts: `.github/scripts/smoke.sh`, `.github/scripts/check-verification.sh`.

| Stage | Trigger | Identity | Gate / Check | Fails On | Enforces (IDs) | Evidence Produced |
|---|---|---|---|---|---|---|
| build: install | PR, push | none (read-only token) | `npm ci` from lock file | missing lock file (today) | Rule 9, checklist B | job log |
| build: tests | PR, push | none | `npm test` with coverage | any failing test (today TC-012) | DoD-02, TC tags | `test-output.txt` |
| build: tag check | PR, push | none | every test has a TC ID, none deprecated | untagged test; TC-024/025 | Test convention, CR-001 | job log |
| build: authz TCs | PR, push | none | TC-010, 014, 019, 027, 029, 033, 039–041, 064 exist | any missing (today 9) | NFR-SEC-002, DoD-02 | job log |
| build: package | PR, push | none | `start` script present; zip with production dependencies, checksum | no start script (today) | Rule 5, ADR-002 | `app-<sha>.zip`, `.sha256` |
| build: SBOM | PR, push | none | `npm sbom` (CycloneDX) | command error | T-012 | `sbom-<sha>.cdx.json` |
| secret-scan | PR, push | none | gitleaks | any finding | T-021 | job log |
| dependency-scan | PR, push | none | `npm audit --audit-level=high` | high or critical | T-012 | job log |
| static-analysis | PR, push | `security-events: write` only | CodeQL (JavaScript) | alerts block merge **only** through the branch ruleset (P-09); the analyze step itself does not fail | T-011 and similar | code-scanning alerts |
| iac-scan | PR, push | none | checkov on `infra/` | any failed check | T-021, T-028 | job log |
| image scan | — | — | **Not applicable**: no image (ADR-002, ADR-016) | — | — | — |
| deploy dev | push to main | `dev` deploy identity (OIDC) | artifact checksum, deploy, smoke test | non-redirect for unauthenticated request | DoD-01, ADR-012 | job log |
| migrate (all envs) | before deploy | `<env>-migrate` identity | **Disabled** (AQ-014) | — | T-028, checklist B | — |
| integration tests dev | after deploy dev | — | **Disabled** (no suite, no test tenant) | — | ADR-012, TC-034… | — |
| deploy test | after dev | `test` deploy identity | same as dev | same | same | job log |
| load test, restore test | after deploy test | — | **Disabled** | — | TC-004, ADR-013 | — |
| verification-gate | before prod | none | latest `VERIFY-*.md` is PASS for this SHA, fail closed | no report, not PASS, other commit (today: FAIL) | checklist E1 | job log |
| approve-prod | before prod | none (no cloud identity) | environment `prod-approval`, required reviewers = named group | not approved | Rule 6 | approval record |
| deploy prod | after approval | `prod` deploy identity | staging slot deploy, smoke, swap, smoke; swap back on failure | smoke failure | DoD-01, Rule 7 | job log |
| rollback | manual | per environment | validates that run and SHA match; prod needs approval; redeploy or swap back; smoke | artifact expired, smoke failure | Rule 7 | job log |
| infra static | PR on `infra/**` | none | `terraform fmt -check`, `init -backend=false`, `validate` | any error | checklist A | job log |
| infra plan / apply | manual | `<env>-infra` / `<env>-infra-apply` | placeholders refused; apply only the reviewed plan | placeholder, changed plan | Rules 1, 6 | `plan.txt` in the log |

Workflow permissions are `{}` at the top and raised per job. Pull requests never receive a cloud identity. Deploy jobs per environment share a concurrency group so two deployments cannot run at once.

**Disabled or deferred gates:**

| Gate | Reason | What enables it |
|---|---|---|
| Database migration (`migrate`) | No schema, no migration tool; runner cannot reach the private database | AQ-014 answered; tool pinned; identity mapped to role `db_migration` |
| Integration tests (dev) | No suite; no Entra test tenant, users E1001, E2002, A001, or app registration | AQ-008, Q-012; suite written |
| Load test TC-004 (test) | No tool or script; data volume open (Q-020) | Q-020 answered; script written |
| Restore test (test) | Manual drill defined in runbook §8; not automated | Owner agrees the procedure; evidence attached to this plan |
| Code-scanning merge gate | Repository setting, not a workflow step | P-09 |
| Entra failure/timeout verification (TC-036, TC-037) | Blocked by Q-012 | Q-012 answered |
| Rate limiting, CSRF, session tests (T-002, T-005, T-022) | No requirement (AQ-007) | AQ-007 answered |

## 6. Configuration Matrix

Values are in `infra/environments/*.tfvars` and were copied from `docs/REQUIREMENTS.md` v0.4, **not** from the application code. The code still has BRL-001 = 4 h and BRL-003 = 15 min, and reads none of these settings (AQ-018).

| Setting | dev | test | prod | Source (SRS/ADR ID) | Notes |
|---|---|---|---|---|---|
| `BOOKING_MAX_DURATION_MINUTES` | 180 | 180 | 180 | BRL-001, SRS v0.4 (CR-001) | 3 h; 09:00–12:30 rejected, 09:00–12:00 accepted |
| `CANCELLATION_CUTOFF_MINUTES` | 30 | 30 | 30 | BRL-003, SRS v0.4 (CR-001) | 13:30 accepted, 13:31 rejected for 14:00 |
| `CHECKIN_RELEASE_AFTER_START_MINUTES` | 15 | 15 | 15 | BRL-004 | Boundary at exactly 15:00 open (Q-002) |
| `BOOKING_RETENTION_MONTHS` | 24 | 24 | 24 | DATA-001 | Anchor = booking end, assumed (Q-016) |
| `AUDIT_MIN_RETENTION_DAYS` | 365 | 365 | 365 | NFR-SEC-004 | A minimum, not a deletion date (Q-015) |
| `RELEASE_JOB_ENABLED` | true | true | true | BRL-004, ADR-007 | Slot-sticky; false in the staging slot; disable switch for rollback |
| `RETENTION_PURGE_ENABLED` | true | true | **false** | DATA-001, Q-016 | Safer reading, AQ-016 |
| `AUDIT_PURGE_ENABLED` | false | false | false | ADR-008, Q-015 | Disabled until Q-015 |
| `RELEASE_JOB_INTERVAL_SECONDS` | 30 | 30 | 30 | ADR-007 | Assumed until Q-002 |
| `BUSINESS_TIME_ZONE` | Asia/Bangkok | Asia/Bangkok | Asia/Bangkok | DR-16, Q-008 | Assumed |
| `ENTRA_SIGNIN_TIMEOUT_SECONDS` | `<<Q-012>>` | `<<Q-012>>` | `<<Q-012>>` | NFR-SEC-001, INT-001, Q-012 (blocking) | Placeholder |
| App Service SKU | B1 | B1 | P0v3 | COST-ESTIMATE S-04 | |
| PostgreSQL SKU | B_Standard_B1ms | B_Standard_B1ms | B_Standard_B2s | COST-ESTIMATE S-03, Expected | prod may drop to B1ms if TC-004 passes (cost alternative) |
| Staging slot | no | no | yes | COST-ESTIMATE S-04, AQ-015 | |
| Delete locks, Key Vault purge protection | off | off | on | checklist A | |
| Budget (USD estimate, monthly) | 36.84 | 36.84 | 150.90 | COST-ESTIMATE section 3 Expected | Low case: 23.31 / 23.31 / 90.22 |

## 7. Secrets Inventory (names only)

| Secret | Purpose | Store | Created By | Owner | Rotation |
|---|---|---|---|---|---|
| `entra-client-secret` | Application's Entra sign-in credential. Not needed if a certificate or federated credential is used (ADR-011, AQ-008) | Key Vault `kv-prj-demo-<env>` (one per environment) | Customer IT / secret owner, by hand | <<owner to provide: AQ-008>> | <<owner to provide: AQ-008>> |
| `session-encryption-key` | Encrypts the session cookie (ADR-005) | Key Vault per environment | Secret owner, by hand (random value) | <<owner to provide: AQ-010>> | <<owner to provide: AQ-007>>; rotation signs every user out |
| (none) database password | Not used: password authentication is off; runtime and migration use managed identities | — | — | — | — |
| (none) pipeline cloud keys | Not used: federated credentials per environment | — | — | — | — |
| `GITLEAKS_LICENSE` (only if the scanner's terms require it) | Secret scan action | GitHub secret | Repository admin | <<owner to provide: AQ-003>> | Per vendor |
| Terraform state | Holds identifiers and one ingestion connection string | State storage account (P-02) | Bootstrap | <<owner to provide: AQ-001>> | Access review (runbook §9) |
| `APPLICATIONINSIGHTS_CONNECTION_STRING` | Telemetry ingestion; set from Terraform; **not treated as a secret by this plan, to be confirmed** (it can only send telemetry) | App setting | Terraform | <<owner to provide: AQ-010>> | — |

GitHub environment **variables** (not secrets, identifiers only): `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_RESOURCE_GROUP`, `AZURE_WEBAPP_NAME`, `ENTRA_AUTHORITY_HOST`, `SMOKE_PROTECTED_PATHS`, `STATE_*`; repository variables `RUNNER_IMAGE`, `ARTIFACT_RETENTION_DAYS`.

## 8. Manual Prerequisites

| # | Prerequisite | Why It Can't Be Automated | Owner | Needed Before | Blocking Question |
|---|---|---|---|---|---|
| P-01 | Confirm subscription, region, landing-zone rules; confirm Azure at all | Customer decision | <<owner to provide: AQ-001>> | Any `plan` | AQ-001, AQ-002 |
| P-02 | Remote-state storage account, container, access control (one state key per environment) | The code cannot create the state it uses | <<owner to provide: AQ-001>> | First `plan` | AQ-021 |
| P-03 | One infrastructure-deployment identity per environment with federated credentials for GitHub environments `<env>-infra` and `<env>-infra-apply`; rights limited to that environment's resource group (create resources and assign roles) | Needs directory and subscription rights | <<owner to provide: AQ-008>> | First `plan` | AQ-008 |
| P-04 | Entra app registration per environment (single tenant, redirect URIs, app role Facility Admin), test tenant with users E1001, E2002, A001; certificate or federated credential if tenant policy allows | Customer tenant | <<owner to provide: AQ-008>> | First apply (client and tenant ids), TC-034 | AQ-008, Q-012, Q-013 |
| P-05 | Entra group that administers PostgreSQL (name and object id) | Directory object | <<owner to provide: AQ-008>> | First apply | AQ-008 |
| P-06 | First application schema migration exists and is applied (tables, exclusion constraint, audit trigger) | Application deliverable, not in the repository | <<owner to provide: AQ-014>> | `db/01-roles.sql` | AQ-014 |
| P-07 | GitHub repository; environments dev, dev-migrate, test, test-migrate, prod, prod-migrate, prod-approval, `<env>-infra`, `<env>-infra-apply`; their variables (section 7); required reviewers for `prod-approval` and `prod-infra-apply` | Repository administration; none exists | <<owner to provide: AQ-003, AQ-010>> | First pipeline run | AQ-003, AQ-010 |
| P-08 | Replace every pin marker (section 11) | Needs network and documentation | Engineer | First pipeline run | — |
| P-09 | Branch ruleset on `main`: protected, review required, code-scanning results and secret scanning required | Repository administration | <<owner to provide: AQ-003>> | First merge | AQ-003 |
| P-10 | Set secret values in each Key Vault (section 7) | Rule 2 | <<owner to provide: AQ-008>> | First application start | AQ-008 |
| P-11 | Name alert recipients, approver group, on-call, owner and cost-centre tags | People not known | <<owner to provide: AQ-010>> | First apply | AQ-010 |
| P-12 | Run `db/01-roles.sql` per environment, then `db/02-verify-roles.sql` in test | Needs the database administrator | <<owner to provide: AQ-014>> | First application start | AQ-014 |
| P-13 | Human-run `apply` per environment (after the placeholders are replaced) | Rule 1 | <<owner to provide: AQ-001>> | Deployment | — |
| P-14 | Restore test and rollback rehearsal in test; attach evidence | Needs a running environment | <<owner to provide: AQ-010>> | Release | AQ-015 |
| P-15 | Customer UAT sign-off | Customer | Facility Manager, Example Co. | Release | Q-011 |
| P-16 | Decide artifact retention window (ADR-016) | Business decision | <<owner to provide: AQ-019>> | First pipeline run | AQ-019 |

## 9. Database Change and Rollback

| Topic | Approach | Verified By |
|---|---|---|
| Migration identity and timing | A dedicated identity (`id-<name>-migration`, federated to GitHub environment `<env>-migrate`) signs in as role `db_migration`; the migration job runs **before** the application switch. **Disabled today** (AQ-014) | Not verified; no schema exists |
| Backward compatibility rule | Expand → migrate → contract (checklist D): each release works with the previous and the next schema; destructive changes only in a later release; "down" scripts are not relied upon in prod | Not verified; needs the first migration |
| Rollback per environment | dev, test (no slot): jobs paused, redeploy previous artifact by SHA, smoke test, jobs resumed. prod: swap the slot back (the previous version stays in `staging`); jobs are slot-sticky so only production runs them. Schema is never rolled back; data is not touched | Not rehearsed (AQ-015) |
| Restore (last resort) | Point-in-time restore into a **new** server, then switch `DB_HOST`; never over the live data without approval. Data-loss window = time since the chosen restore point; RPO not stated (Q-019). A restore can bring back purged personal data (Q-016) and loses audit entries after the restore point; the purge is re-run afterwards. Audit data is never deleted by a rollback | Restore test not run |

## 10. Backup, Restore, Monitoring and Cost

| Topic | Setting | Source / Assumption | Test |
|---|---|---|---|
| Backup retention | `backup_retention_days = 7`, geo-redundancy off, single region | ⚠ Assumed: platform PITR window (ADR-013, Q-019). Value unverified | Restore drill in test (P-14) |
| Restore test | New server from a restore point, switch, verify (runbook §8) | ADR-013, checklist C | Not run |
| Alerts → action | Job missed (release, retention), failed requests, sign-in failures, database connection failures → action group → recipients (AQ-010). First three actions per alert in runbook §6 | ADR-010. Thresholds are PROPOSED starting values (5 per window), no requirement gives numbers (AQ-006, AQ-007). Alert queries need events the application must emit (AQ-018) | None; needs a deployed application |
| Budget alert vs. cost estimate | Monthly budget 36.84 / 36.84 / 150.90 USD (Expected case); notifications at 80 % actual, 100 % actual, 100 % forecast | COST-ESTIMATE section 3; 4 TBV lines and remote-state storage excluded; billing currency applies | Not deployed |

## 11. Pin Before First Run

| Item | Where | Why It Could Not Be Pinned Now |
|---|---|---|
| 1. Terraform CLI version | `infra/versions.tf` (comment), `infra.yml` `TERRAFORM_VERSION` | Not installed, no network |
| 2. `azurerm` provider version and `.terraform.lock.hcl` | `infra/versions.tf` | Not verifiable offline; attribute names in `modules/*` depend on it |
| 3. PostgreSQL major version | `infra/environments/*.tfvars` `postgres_version` | No ADR states it; not verifiable |
| 4. Commit SHAs of `actions/checkout`, `actions/setup-node`, `actions/upload-artifact`, `actions/download-artifact`, `azure/login`, `hashicorp/setup-terraform`, `gitleaks/gitleaks-action`, `github/codeql-action` (init and analyze) | all workflows (`<<PIN-SHA-…>>`) | No network; Rule 9 |
| 5. checkov version | `pipeline.yml` `CHECKOV_VERSION` | No network |
| 6. Runner image label and the Azure CLI version it carries | repository variable `RUNNER_IMAGE` | Not verifiable; no floating label written |
| 7. `azure.extensions` parameter name and value (`BTREE_GIST`) | `modules/database/main.tf` | Written from memory |
| 8. Function that maps a managed identity to a PostgreSQL role | `infra/db/01-roles.sql` step 3 | Shown as an unverified shape only |
| 9. App Service runtime stack string (`22-lts`) | `infra/environments/*.tfvars` | Platform offers major-version stacks only, so the patch level floats; string unverified |
| 10. Tier facts: Always On and VNet integration on Basic B1, no slot on Basic B1, VNet and private DNS on burstable PostgreSQL, 7-day default backup | section 4 | Source documentation not available |
| 11. Diagnostic categories (`AppServiceAppLogs`, `AppServiceConsoleLogs`, `AppServicePlatformLogs`, `audit`, `allLogs`), metric names (`requests/failed`, `connections_failed`), alert window values (`P2D`) | `modules/*` | Written from memory |
| 12. Key Vault reference syntax in app settings (`@Microsoft.KeyVault(VaultName=…;SecretName=…)`) | `infra/main.tf` | Written from memory |
| 13. Private DNS zone name rule for PostgreSQL | `modules/network/main.tf` | Written from memory |
| 14. `package-lock.json` (and a `start` script) | repository root | Not in the repository; I did not modify application files (AQ-012) |
| 15. `npm sbom` and `npm audit` behaviour on the pinned Node 22.6.0 / npm 10.8.2 | `pipeline.yml` | Not run (no lock file, no network) |
| 16. Scanner licence terms for `gitleaks-action` in an organisation | `pipeline.yml` | Not verifiable |
| 17. Value of `ARTIFACT_RETENTION_DAYS` and the plan limit on it | repository variable | Owner decision (AQ-019) |

## 12. Validation Performed

| Check | Tool / Version | Command | Result |
|---|---|---|---|
| Node and npm present | node v22.6.0, npm 10.8.2 | `node --version; npm --version` | OK. Matches the version used by the verification report |
| Unit tests | Node test runner, v22.6.0 | `npm test` (project root) | 14 tests: 13 pass, **1 fail** (TC-012), exit 1. Same as the verification report |
| Tool inventory | Git Bash `command -v` | loop over node, npm, git, terraform, tofu, az, bicep, tflint, checkov, tfsec, trivy, gitleaks, actionlint, yamllint, shellcheck, docker, syft, semgrep, psql | Found: node, npm, git, az. Missing: all others |
| Shell syntax of the two helper scripts | GNU bash 5.2.37 | `bash -n .github/scripts/smoke.sh`, `bash -n .github/scripts/check-verification.sh` | OK (syntax only; no static analysis of behaviour) |
| Verification gate against the real report | bash script above | `bash .github/scripts/check-verification.sh <fake sha>` in the project root | Exit 1: report is FAIL. Gate fails closed as intended |
| Verification gate self-test | same | run in a scratch copy where "FAIL" was replaced by "PASS": matching SHA, other SHA, no report | exit 0, exit 1, exit 1 as intended (copy outside the project) |
| Pipeline gate logic dry run | `grep`, `node -e`, `ls` | tag check, deprecated-tag check, authorization TC list, `start` script check, lock-file check | Untagged: `test/cancel.test.js:50`; deprecated: `test/reminders.test.js:9`; missing TCs: 014, 019, 027, 029, 033, 039, 040, 041, 064; no `start` script; no `package-lock.json` |
| Placeholder / pin marker count | `grep -c` | `grep -rn "<<PIN" .github infra \| wc -l`; placeholder lines in `dev.tfvars` | 33 pin markers; 11 non-comment placeholder lines in `dev.tfvars` |
| Git repository | git | `git rev-parse --show-toplevel` | Not a Git repository: no commit SHA exists |
| YAML parse | Python 3.14.0b2 via `py` | `py -c "import yaml"` | PyYAML not installed, so the workflows were **not** parsed |

None of these checks validate the Terraform, the SQL, the YAML or any cloud behaviour. I did not run `az`, `terraform`, `git push`, any install or any download.

**Static review against checklist §A–§D (reading only, not validation).** A heuristic `grep` for passwords, keys, `sig=`, private-key headers and GUIDs over `infra/`, `.github/`, `docs/deployment/` and ADR-014…016 found nothing. Reading found these remaining gaps, which are listed rather than hidden: versions are not pinned (§A last row, §B third-party steps: section 11); tags are absent on resource types that cannot carry them (role assignments, locks, diagnostic settings, subnets); the rollback workflow was written but never dry-run reviewed (§B); the audit trigger and exclusion constraint are not in the repository (§A database roles: AQ-014); no control exists for T-002, T-003, T-005, T-022 (no requirement, AQ-007); the `terraform fmt` alignment of `infra/main.tf` is probably not canonical.

**Not run** (with the command to run in CI or by the team):

| Check | Why not run | Command |
|---|---|---|
| Terraform format | Terraform not installed | `terraform -chdir=infra fmt -check -recursive` (expect to fix alignment in `main.tf` first) |
| Terraform validate | Terraform not installed; provider needs a download | `terraform -chdir=infra init -backend=false && terraform -chdir=infra validate` |
| Terraform lint | tflint not installed | `tflint --recursive` in `infra/` |
| IaC misconfiguration scan | checkov not installed | `checkov -d infra --framework terraform` |
| Workflow lint | actionlint not installed | `actionlint .github/workflows/*.yml` |
| Shell lint | shellcheck not installed | `shellcheck .github/scripts/*.sh` |
| Secret scan | gitleaks not installed | `gitleaks detect --source .` |
| Dependency audit | needs lock file and registry access | `npm audit --audit-level=high` |
| SBOM | needs lock file | `npm sbom --sbom-format cyclonedx` |
| Static analysis | CodeQL runs in GitHub | job `static-analysis` |
| SQL syntax and role checks | psql not installed, no database | `psql -v ON_ERROR_STOP=1 -f infra/db/01-roles.sql` then `-f infra/db/02-verify-roles.sql` in test |
| YAML parse | no YAML parser | `actionlint`, or `yamllint .github` |
| Plan | no cloud access | `terraform plan -var-file=environments/<env>.tfvars` through the `infra` workflow |
| Load test TC-004, restore test, rollback rehearsal | nothing deployed | P-14 |

## 13. Provisional Dependencies

| File | Depends On | ADR Status |
|---|---|---|
| `infra/versions.tf`, `backend.tf`, `variables.tf`, `main.tf`, `outputs.tf` | ADR-001, ADR-014 (and ADR-007 for the job settings) | ADR-001 Proposed — blocked by AQ-001; ADR-014 Proposed; ADR-007 Proposed — blocked by Q-002 |
| `infra/modules/network` | ADR-001, ADR-004, ADR-014 | Proposed (ADR-001 blocked by AQ-001) |
| `infra/modules/monitoring` | ADR-010, ADR-007, ADR-001, ADR-014 | Proposed (ADR-007 blocked by Q-002) |
| `infra/modules/secrets` | ADR-011, ADR-001, ADR-014 | Proposed |
| `infra/modules/database` | ADR-004, ADR-013, ADR-008, ADR-001, ADR-014 | Proposed |
| `infra/modules/identity` | ADR-011, ADR-012, ADR-015, ADR-001, ADR-014 | Proposed |
| `infra/modules/compute` | ADR-002, ADR-005, ADR-007, ADR-011, ADR-001, ADR-014 | Proposed (ADR-007 blocked by Q-002) |
| `infra/modules/budget` | COST-ESTIMATE (rests on ADR-001), ADR-014 | Proposed — blocked by AQ-001 |
| `infra/environments/*.tfvars` | ADR-001, ADR-007, ADR-013, ADR-014 | Proposed |
| `infra/db/01-roles.sql` | ADR-008, ADR-012, ADR-004, ADR-009 | Proposed (ADR-009 blocked by Q-025) |
| `infra/db/02-verify-roles.sql` | ADR-008, ADR-012 | Proposed |
| `.github/workflows/pipeline.yml` | ADR-012, ADR-015, ADR-016, ADR-001 | Proposed |
| `.github/workflows/deploy-environment.yml` | ADR-012, ADR-015, ADR-016, ADR-007, ADR-001 | Proposed (ADR-007 blocked by Q-002) |
| `.github/workflows/rollback.yml` | ADR-012, ADR-015, ADR-016 | Proposed |
| `.github/workflows/infra.yml` | ADR-014, ADR-015, ADR-001 | Proposed |
| `.github/scripts/smoke.sh` | ADR-005, ADR-012, ADR-015 | Proposed |
| `.github/scripts/check-verification.sh` | ADR-012, ADR-015 | Proposed |
| `docs/deployment/RUNBOOK.md` | all of the above | Proposed |

## 14. Deployment Questions

Existing questions that block the release or its first run: Q-002, Q-012, Q-025, Q-011 (blocking in the backlog), AQ-001 (blocking in the architecture), and AQ-003, AQ-004, AQ-008, AQ-010 (non-blocking for design, but each is a manual prerequisite here).

| AQ-ID | Question | Blocking? | Owner |
|---|---|---|---|
| AQ-012 | What is the deployable application? The repository is a domain module with an in-memory store and no HTTP layer, sign-in, database access, audit store or jobs. `package.json` has no `start` script and there is no `package-lock.json`. Which route(s) can the smoke test call (`SMOKE_PROTECTED_PATHS`)? Also the SA's note that "the build passed through verification" conflicts with the report (FAIL, 2 of 13 stories) | **Y** | Engineer, SA |
| AQ-013 | Where will the verification evidence live for the prod gate? `docs/verification/` is in `.gitignore`, so a checkout does not contain it, and the report names a commit range, not a released SHA (a squash or merge commit has another SHA). Needs a committed or attached machine-readable result per release commit | **Y** | SA, Engineer |
| AQ-014 | How does the pipeline run database migrations against a private database (self-hosted runner in the VNet, in-app migration at start-up, or temporary public access)? Which migration tool? Which identity does the in-app purge use (`db_runtime` or a separate `db_retention`)? Who runs `db/01-roles.sql`? | **Y** | SA, Customer IT |
| AQ-015 | Test (Basic B1) has no slot but prod (P0v3) does, and ARCHITECTURE says test is "same shape as prod". Should test use a tier with slots so the prod rollback can be rehearsed (checklist E7)? Cost impact not priced | **Y** | SA, Customer |
| AQ-016 | Keep hard-delete purge of bookings off in prod until Q-016 is answered (this plan's safer reading of ARCHITECTURE §8.4)? Who enables it, when (not needed before the first bookings reach 2 years)? | N | SA |
| AQ-017 | One Log Analytics workspace per environment (this plan) or one shared (ADR-010)? Cost effect against COST-ESTIMATE S-05 | N | SA |
| AQ-018 | Application contract: the application must read the named settings (section 6) instead of hard-coded values (today BRL-001 = 4 h, BRL-003 = 15 min), emit the events `job.release.completed`, `job.retention.completed`, `auth.signin.failed`, scrub personal data from logs (T-019), and create the audit trigger and exclusion constraint in its migration. Confirm names and owner | **Y** | Engineer, SA |
| AQ-019 | How long must an older artifact stay available for rollback (sets `ARTIFACT_RETENTION_DAYS`, ADR-016)? | N | SA, Operator |
| AQ-020 | Test data: "synthetic" or "synthetic / masked" (ARCHITECTURE §9 vs ADR-012)? Is there an approved masking process? This plan allows synthetic only | N | SA, Customer |
| AQ-021 | Who owns and pays for the Terraform state storage account (not in the architecture or the cost estimate)? | N | Customer IT |

## 15. Commands Executed in This Session

None touched a cloud or a remote system. Local commands, all read-only except the file writes listed under outputs:

1. File reads and listings: `ls -la` in the project root; `cat` of ADR-001 … ADR-013, `.gitignore`, `src/store.js`, `.editorconfig`; `sed -n 1,30p src/bookings.js`; `head -3 docs/stories/traceability.csv`; `grep` over `src/`, `test/`, `docs/`.
2. `python3 --version` (not available: Windows Store stub, no output used).
3. Tool inventory: `for t in node npm git terraform tofu az bicep tflint checkov tfsec trivy gitleaks actionlint yamllint shellcheck docker syft semgrep psql; do command -v $t …; done; node --version; npm --version`.
4. `git -C . rev-parse --show-toplevel` → not a Git repository.
5. `npm test` → 13 pass, 1 fail.
6. `node --help | grep -i test-coverage` (to confirm the coverage flag exists in Node 22.6.0).
7. `bash --version`; `bash -n` on both scripts; `bash .github/scripts/check-verification.sh <fake sha>`; the same script against a scratch copy outside the project (`gate-selftest/` in the session scratchpad).
8. Dry runs of the pipeline's gate logic (`grep`, `node -e`, `ls`), the SHA-extraction `grep`/`sed` pipeline, `py -V` and `py -c "import yaml"` (module missing).
9. `mkdir -p` for the output folders and a shell loop that generated the three `.tfvars` files.
10. Final read-only checks: `grep -rn "<<PIN" .github infra | wc -l`, the heuristic secret `grep -rniE …` over the outputs, `find … -type f | sort`, and `ls -l` of the SRS, architecture, report and source files to confirm they were not modified.

Not run: `az` (installed, deliberately unused), `terraform`, `git push`, any install or download, any web access.
