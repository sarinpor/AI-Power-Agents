# Operations Runbook — Meeting Room Booking (PRJ-DEMO)

> **Status: DRAFT, NOT REHEARSED.** No environment exists and the application cannot be deployed yet (`DEPLOY-PLAN.md` section 1: NOT READY). Every procedure below is a design that nobody has run. Commands marked "confirm syntax" were written without documentation. Rehearse them in test (plan P-14) before relying on them.

| Field | Value |
|---|---|
| Applies to | Release candidate, environments dev, test, prod (none deployed) |
| Last reviewed | 2026-11-30 |
| Operator / on-call | <<owner to provide: AQ-010>> |

## 1. Quick Reference

| Need | Where |
|---|---|
| Deploy | §3 |
| Roll back | §4 |
| Alert fired | §6 |
| Restore data | §8 |
| Who to call | §12 |

## 2. System at a Glance

One web application (server-rendered, with two in-process scheduled jobs) runs on Azure App Service, signs users in through Microsoft Entra ID, stores rooms, bookings and audit entries in one PostgreSQL server, reads its secrets from Key Vault and reports to Application Insights and Log Analytics. Each environment (dev, test, prod) has its own copy of every resource. Source: ARCHITECTURE sections 4 and 9.

| Component | Where it runs | Depends on |
|---|---|---|
| Web app (`app-prj-demo-<env>`) | App Service plan `asp-…` (prod: P0v3 with a `staging` slot; dev, test: B1) | Entra ID, PostgreSQL, Key Vault |
| Release job | Inside the web app, every 30 s (assumed, Q-002) | PostgreSQL (advisory lock) |
| Retention job | Inside the web app, at least daily. **Off in prod** (AQ-016) | PostgreSQL |
| PostgreSQL Flexible Server (`psql-prj-demo-<env>`) | Private network only | Private DNS zone, Entra identities |
| Key Vault (`kv-prj-demo-<env>`) | Azure | Runtime identity (`Key Vault Secrets User`) |
| Application Insights, Log Analytics | Azure | — |
| Entra ID | Customer tenant (external) | — |

## 3. Routine Deployment

1. **Before:** the latest verification report is PASS for this commit (the pipeline checks it and stops otherwise); the change is approved by the named approver group (<<owner to provide: AQ-010>>); change window agreed; no active incident (§10); budget alert not firing.
2. **Run:** a push to `main` starts the `pipeline` workflow. It builds once, scans, deploys to dev and test, runs the checks, waits for the `prod-approval` environment, then deploys to the prod `staging` slot, runs the smoke test, swaps, and runs the smoke test again. The approver opens the run, reads the test results and the verification gate, then approves or rejects.
3. **Verify:** smoke test results in the job log (an unauthenticated request must be redirected to sign-in); Application Insights failed requests and the job-heartbeat alert quiet for 15 minutes after the swap; sign in as a test user and open the search page.
4. **After:** record the commit SHA, the run number and the approver; tell the delivery team and the customer's operator; keep the artifact retention (ADR-016) in mind: the previous release must stay available for rollback.

Infrastructure changes use the separate `infra` workflow (plan, review, apply); never change Azure resources by hand except in an incident, and then record it in §11 and make the code match.

## 4. Rollback

```mermaid
flowchart TD
  A[Problem after release] --> B{Data or schema damaged?}
  B -- No --> C[Application rollback per environment tier]
  B -- Yes --> D[Stop jobs, assess, restore procedure §8]
  C --> E[Run smoke tests]
```

| Environment | Method | Steps | Time to Complete | Verified |
|---|---|---|---|---|
| prod | Swap the staging slot back (previous version is still in it), or redeploy an earlier artifact | 1. Run workflow `rollback`, environment `prod`, method `swap-back` (or `redeploy` with the earlier commit SHA and its run id), give the reason. 2. Named approver approves. 3. Read the smoke test result. 4. Check alerts for 15 minutes | Not measured | **No** |
| test | Redeploy an earlier artifact by SHA (no slot on Basic B1) | Workflow `rollback`, environment `test`, method `redeploy`. Jobs are paused before and resumed after the smoke test | Not measured | **No** |
| dev | Same as test | Same | Not measured | **No** |

Rules that apply to every rollback:
- **Before any rollback:** pause the scheduled jobs using the documented switch (`RELEASE_JOB_ENABLED`, `RETENTION_PURGE_ENABLED`; the `redeploy` method does this itself on dev and test; in prod the switches are slot-sticky, so only the production slot runs jobs). **After:** re-enable, smoke test.
- The artifact must still exist (retention window, AQ-019). If it has expired the workflow fails: rebuilding is not the same artifact. Decide with the SA.
- A rollback never changes the schema and never deletes audit data. Migrations are forward-only and backward compatible; if the previous version cannot run on the new schema, use §8, not a "down" script.
- Configuration rollback: parameters live in `infra/environments/*.tfvars`; revert the commit and run `infra` plan and apply. Secret changes follow §9.

## 5. Scheduled Jobs

| Job | Schedule / Trigger | Safe to Re-run? | Disable Switch | Failure Action |
|---|---|---|---|---|
| Release job (BRL-004, US-005) | Every 30 s (assumed until Q-002), guarded by a PostgreSQL advisory lock | Designed to be idempotent (ADR-007); not yet tested | App setting `RELEASE_JOB_ENABLED=false` | Alert "job missed" (§6). Bookings stay Confirmed and rooms stay blocked until the next successful run; check the web app is up, then the logs |
| Retention job (DATA-001, US-013) | At least daily; **disabled in prod** (`RETENTION_PURGE_ENABLED=false`, AQ-016) | Designed to be idempotent (set-based delete); hard delete cannot be undone except by restore | `RETENTION_PURGE_ENABLED=false` | Alert "job missed" (dev, test). In prod no alert exists while it is off |
| Audit purge (NFR-SEC-004) | **Disabled everywhere** until Q-015 | n/a | `AUDIT_PURGE_ENABLED=false` (do not change without the SA) | n/a |

## 6. Alerts

Thresholds are proposed starting values (DEPLOY-PLAN §10); recipients come from <<owner to provide: AQ-010>>. The first two events must be emitted by the application (AQ-018).

| Alert | Meaning | First Three Actions | Escalate To |
|---|---|---|---|
| `alert-…-job-release-missed` | The release job did not report completion in the last 10 minutes (BRL-004, T-023): no-show rooms are not being freed | 1. Check the web app is running and Always On is on (App Service overview). 2. Check logs for the job's last error and whether `RELEASE_JOB_ENABLED` was left `false` after a rollback. 3. Restart the web app; if the job still does not report, roll back (§4) | <<owner to provide: AQ-010>> |
| `alert-…-job-retention-missed` (dev, test) | The retention job did not report within 2 days | 1. Check `RETENTION_PURGE_ENABLED`. 2. Check logs for database errors. 3. Run again after fixing; escalate if data older than 2 years remains | <<owner to provide: AQ-010>> |
| `alert-…-failed-requests` | Failed requests above the threshold (ADR-010) | 1. Open Application Insights, failures view: which operation and since when. 2. Compare with the last deployment time; if it started at the release, roll back (§4). 3. Check database and Entra alerts below | <<owner to provide: AQ-010>> |
| `alert-…-signin-failures` | Entra sign-in failures above the threshold (INT-001, T-024) | 1. Check Microsoft service health for Entra. 2. Check the app registration: redirect URI, expiry of the client secret or certificate, Key Vault secret still present. 3. Existing sessions keep working; tell the customer sign-in is affected | <<owner to provide: AQ-008>> |
| `alert-…-db-connections-failed` | Failed database connections above the threshold (T-025) | 1. Check the server state and recent maintenance in the portal. 2. Check the connection count against the tier limit; restart the web app to reset pools. 3. If the server is unavailable, go to §8 | <<owner to provide: AQ-010>> |
| Budget alert (80 % actual, 100 % actual, 100 % forecast) | Spend is above the estimate for the environment | 1. Open cost analysis, find the resource. 2. Check for forgotten test resources or a scaled-up tier. 3. Tell the SA before changing sizes | <<owner to provide: AQ-010>> |

## 7. Common Problems

| Symptom | Likely Cause | Check | Fix |
|---|---|---|---|
| Users cannot sign in | Entra outage, expired client secret, wrong redirect URI | Alert `signin-failures`; app registration | Renew the secret in Key Vault (§9); correct the redirect URI (customer IT) |
| Application does not start after a deploy | Missing secret in Key Vault, Key Vault reference unresolved, wrong runtime stack | App settings page: reference status; log stream | Set the secret (§9); fix the setting through `infra` |
| "Room already booked" for a free room | Released booking not freed because the release job is not running | Alert `job-release-missed`; job switch | §5 and §6 |
| Both versions seem active after a deploy | Staging slot still holds the previous version (normal after a swap) | Slot list | Nothing; jobs run only in the production slot |
| Deployment refused with "placeholder" or "unpinned" | Pins or tfvars placeholders not replaced | Workflow log | DEPLOY-PLAN §8 and §11 |
| Rollback fails: artifact not found | Retention window passed | Run list | Ask the SA (AQ-019); do not rebuild silently |
| Database permission denied for the application | Roles not mapped or schema created by another role | Roles script not run, or tables owned by the wrong role | `infra/db/01-roles.sql` (database administrator) |

## 8. Backup and Restore

| Item | Procedure |
|---|---|
| Backup schedule and retention | Platform point-in-time recovery; configured window `backup_retention_days = 7` (assumed, ADR-013 and Q-019; value unverified). Single region, no geo-redundancy, no replica |
| Restore to a new instance | 1. Declare an incident (§10); pause the jobs (§4). 2. Choose the restore time (UTC) just before the damage. 3. A person with rights restores the server to a **new** server name from that time (portal, or `az postgres flexible-server restore` — confirm syntax). Never restore over the live server without the SA's approval. 4. Re-apply the Entra database administrator and the role mapping (`db/01-roles.sql`) if the restore does not carry them: to be confirmed in the rehearsal. 5. Point the application at the new server by changing `DB_HOST` through `infra` (or a recorded manual change) and restart. 6. Keep the old server until the SA confirms |
| Verify after restore | Smoke test (§3); open the search page; count bookings and audit entries against the expected numbers; check the runtime role still cannot update or delete audit rows (`db/02-verify-roles.sql`); resume the jobs |
| Data-loss window and consequences (e.g. retention rules, audit) | Everything written after the restore time is lost, including audit entries (never to be deleted on purpose). RPO/RTO are not defined (Q-019). A restore can bring back bookings already purged under DATA-001 (personal data, Q-016): run the retention job after the restore (prod: only after the SA enables it). Tell the customer which bookings may need to be re-entered |
| Restore drill (frequency, last done) | In test, before release (checklist E7). Frequency <<owner to provide: AQ-010>>. Last done: **never** |

## 9. Secrets and Access

| Task | Procedure | Frequency |
|---|---|---|
| Rotate `entra-client-secret` | The customer's identity administrator creates a new credential in the app registration, the secret owner adds it as a new version in the environment's Key Vault, the application picks it up (restart if the reference is cached), check sign-in works, then the old credential is removed. If a certificate or federated credential is used, follow that procedure instead (AQ-008) | <<owner to provide: AQ-008>> |
| Rotate `session-encryption-key` | Add a new version in Key Vault and restart. All users are signed out | <<owner to provide: AQ-007>> |
| Access review | Review who can: approve prod (`prod-approval` reviewers), administer the database (Entra group, P-05), read Key Vault secrets, write to the state storage, read prod logs. Remove what is not needed | <<owner to provide: AQ-010>> |
| Revoke a leaver | Remove from the Entra groups (database administrator, approvers), the GitHub repository and environments, Azure role assignments; check for personal access tokens; no shared secret exists to change except the ones above (rotate them if the leaver had Key Vault access) | At departure |

## 10. Incident Handling

1. Detect → 2. Triage severity → 3. Contain → 4. Communicate → 5. Fix or roll back → 6. Review.

| Severity | Definition | Response Target | Notify |
|---|---|---|---|
| <<owner to provide: AQ-010>> | The SRS gives no availability, support-hour or response requirement (Q-019), so none is written here | <<owner to provide: AQ-010>> | <<owner to provide: AQ-010>> |

Containment options in order of least impact: pause a job with its switch (§5); roll back the application (§4); restore data to a new server (§8). Record every manual change in §11. Personal data in an incident (employee ids, booker names) is handled under the customer's PDPA process (AQ-002).

## 11. Change Log

| Date | Change | By |
|---|---|---|
| 2026-11-30 | First draft prepared from the architecture. Not rehearsed | AI-assisted (Claude), SA review pending |

## 12. Contacts

| Role | Name | Channel |
|---|---|---|
| Operator / on-call | <<owner to provide: AQ-010>> | <<owner to provide: AQ-010>> |
| Production approver group | <<owner to provide: AQ-010>> | <<owner to provide: AQ-010>> |
| Customer identity administrator (Entra) | <<owner to provide: AQ-008>> | <<owner to provide: AQ-008>> |
| Database administrator group | <<owner to provide: AQ-008>> | <<owner to provide: AQ-008>> |
| Cloud subscription owner | <<owner to provide: AQ-001>> | <<owner to provide: AQ-001>> |
| SA | <<owner to provide: AQ-010>> | <<owner to provide: AQ-010>> |
| Customer business owner (Facility Manager, Example Co.) | named in the SRS as approver | <<owner to provide: AQ-010>> |
