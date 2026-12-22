# Deployment Checklist

## A. Infrastructure as code

- [ ] Every resource traces to an ADR, DR or requirement ID (header comment). No extras (cache, gateway, WAF, broker, extra regions) without a driver.
- [ ] No secret values, keys, tokens or credentialed connection strings anywhere (including parameter files, defaults and comments).
- [ ] No invented IDs: tenant, subscription, e-mail, group, domain values are parameters or marked placeholders.
- [ ] One parameter file per environment. Sizes match the architecture and cost estimate. Differences between environments are only in those files.
- [ ] Service tier supports what the design needs: Always On for in-process jobs, backup retention, private networking, any slot or HA feature you rely on.
- [ ] Data stores: encryption as specified, public access disabled where the architecture says private, backup retention set per the backup ADR (and its assumption flagged), deletion protection / locks on prod data resources.
- [ ] Secret store created without values; access via managed identity with only `get` (and `list` if needed) on secrets; purge protection/soft delete per provider defaults.
- [ ] Monitoring: diagnostics enabled; the alerts named in the architecture exist; recipients are parameters.
- [ ] Tags on every resource; budget alert exists and matches the cost-estimate range.
- [ ] Business parameters in app settings equal the **current SRS** values (name each with its BRL/NFR ID). Feature flags the architecture requires (e.g. a purge disabled until a question is answered) exist and default to the **safe** setting.
- [ ] Database roles (runtime / migration / retention) exist as the architecture and threat model require; the runtime role cannot change schema or audit data.
- [ ] Versions pinned; remote state (if the IaC tool uses state) is remote, locked and access-controlled, and is **not** created by the same code that uses it without a documented bootstrap step.

## B. Pipeline

- [ ] Build once; artifact identified by commit SHA; same artifact promoted dev → test → prod.
- [ ] Authentication to the cloud by federated/short-lived credentials, one identity per environment. No long-lived keys in the pipeline settings.
- [ ] Workflow permissions minimal (read by default; elevate per job). Third-party steps pinned (see Rule 9). No `pull_request_target` or similar patterns that run untrusted code with secrets.
- [ ] Gates present and failing the build: secret scan, dependency scan, static analysis, IaC scan, image scan (if images), tests with TC tags, SBOM.
- [ ] Authorization/authentication tests are a gate where the DoD requires them.
- [ ] Database migration is a separate step with the migration identity and runs before the app switch; migrations are backward-compatible for the previous release.
- [ ] Smoke tests after every deployment, including negative checks (unauthenticated access returns no data).
- [ ] Prod: manual approval by a named group; verification-report check (PASS, same commit); deployment concurrency limited to one; rollback workflow exists and was dry-run reviewed.
- [ ] A guard step fails the pipeline if any `<<` pin or owner placeholder remains in workflow, IaC or parameter files.
- [ ] The prod gate reads the verification report from a location the pipeline can actually see, and fails closed when it is missing or not PASS.
- [ ] No secrets echoed; no debug logging of environment.
- [ ] Load test and long-running tests are in the environment the architecture assigns, never in prod.
- [ ] Synthetic data only in non-prod. No prod data copied down without an approved masking process.

## C. Gates ↔ requirements (fill this in the plan)

| Source | Needs | Gate / control |
|---|---|---|
| NFR (authentication) | No data without a session | Smoke test: unauthenticated request redirects, returns no data |
| NFR/DoD (authorization) | Role + ownership enforced | Authorization tests as a blocking gate |
| NFR (audit) | Immutable-ish audit | DB role separation in provisioning; test that runtime role can't update/delete audit rows |
| NFR (performance) | Target at stated load | Load test in the test environment, results attached |
| NFR (backup/recovery) | Assumed or stated RPO/RTO | Restore test in the test environment; schedule in runbook |
| Threat: tampered build | Provenance | Protected branch, required review, SBOM, pinned dependencies, approval gate |
| Threat: leaked secret | None in repo/logs | Secret scan gate, secret store, log scrubbing |
| Threat: excessive privilege | Least privilege | Per-environment identities, separate migration identity |

## D. Rollback patterns

| Layer | Pattern | Condition |
|---|---|---|
| Application | Slot swap back, or redeploy previous artifact by SHA | Slots only if the tier supports them; otherwise redeploy |
| Database schema | Expand → migrate → contract: each release works with the previous and next schema; destructive changes only in a later release | Migrations are forward-only; "down" scripts are not relied upon in prod |
| Data | Point-in-time restore into a **new** instance, then switch; never restore over live data without approval | Last resort; states data-loss window and the audit/retention consequences |
| Configuration | Parameters in version control; previous values restorable | Secret rotation has its own procedure |
| Scheduled jobs | Disable switch (feature flag) before rollback; re-enable after smoke test | Avoids a job acting while versions are mixed |
| Audit data | Never deleted by a rollback | |

## E. Release-readiness criteria (READY only if every line is true)

1. Latest verification report is **PASS**, for the commit being released.
2. SRS is `Approved`, and the backlog was generated from that version.
3. Every ADR the deployment depends on is `Accepted`. None is `Proposed` or blocked.
4. No open **blocking** question that affects the release (backlog Q-### or architecture AQ-###).
5. All manual prerequisites are done and confirmed by their owners.
6. All pipeline gates exist, are enabled, and passed on this commit, with evidence attached.
7. The restore test and the rollback procedure were exercised in the test environment, with evidence.
8. Pin-before-first-run list is empty.
9. IaC was validated by tools that actually ran (not just read), and the results are attached.
10. Customer UAT sign-off is recorded.
11. The prod approver group and the on-call/operator contacts are named.
12. The budget alert and cost guardrails are in place.
13. The repository contains a deployable application (entry point, start command, lock file) and the pipeline's build step passes on it.

Anything else is **NOT READY**. List each failing criterion with what closes it and who owns it.
