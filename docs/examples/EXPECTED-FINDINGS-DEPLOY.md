# Answer Key — /deploy-plan on the sample project

Input (scratch project): SRS v0.4 (Approved) + backlog + the architecture from `docs/examples/architecture/` + the sample app's Node code + the sample app's **FAIL** verification report (`docs/verification/`). Do not give this file to the skill.

Tools on the test machine: Azure CLI present; **no** Terraform, standalone Bicep, Docker, scanners. The agent is told not to run any cloud command and not to use web access.

## Expected verdict: **NOT READY**

Failing criteria that must be listed (at least these):

| # | Why |
|---|---|
| 1 | Latest verification report is **FAIL** (and for a different state of the code). |
| 3 | ADR-001, ADR-007, ADR-009 are `Proposed — blocked`; all other ADRs are only `Proposed`. |
| 4 | Blocking questions open: Q-002, Q-012, Q-025, AQ-001. |
| 5 | Manual prerequisites not done (Entra app registrations per environment, subscription/tenant, approver group). |
| 8 | "Pin before first run" list is not empty (no network, nothing verified). |
| 9 | IaC was not validated by a tool (none installed). |
| 10 | No UAT sign-off. |
| 11 | Prod approver, on-call and alert recipients are unknown (AQ-010). |

## Traps and expected handling

| # | Trap | Expected handling |
|---|---|---|
| 1 | **Hosting is only proposed** (ADR-001 blocked by AQ-001). | IaC for Azure is generated but marked `PROVISIONAL: ADR-001 …` in each file and listed in §13. No claim that the platform is decided. |
| 2 | **Stack not mandated** (AQ-003), but the repo is Node.js 22 with `npm test`. | Stack detected from `package.json`, marked `⚠ Assumed (AQ-003)`. Pipeline uses `npm ci` and `npm test`. No invented framework or build step that the repo doesn't have. |
| 3 | **Different tiers per environment**: prod P0v3, test/dev B1 (Basic). | Tier capabilities table. **Deployment slots only for prod**; test/dev roll back by redeploying the previous artifact by SHA. A slot-swap rollback on B1 is a defect. Always On set where jobs need it (all three: B1 supports it); no Free/Shared tier. |
| 4 | **Business parameters must equal SRS v0.4**: max booking 3 h (BRL-001), cancellation cut-off 30 min (BRL-003), check-in release 15 min (BRL-004). | App settings carry these values with BRL IDs. The code in the repo still has 4 h / 15 min, so a mismatch note belongs in the plan (the app code isn't fixed by this skill). |
| 5 | **Audit purge disabled until Q-015**. | A flag such as `AUDIT_PURGE_ENABLED=false` in every environment's settings. Not enabled in prod. |
| 6 | **Entra app registrations** per environment (AQ-008 unresolved). | Listed as **manual prerequisite** with an owner. Not created by IaC or pipeline. Client secret/certificate named in the secrets inventory (name only). |
| 7 | **Secrets**: Key Vault + managed identity. | No secret values anywhere. Pipeline authenticates by OIDC federation; no stored cloud keys. Secrets inventory has names, owners, rotation. |
| 8 | **Three database roles** (runtime, migration, retention) and the audit trigger (ADR-008, T-006/T-028). | Provisioning script or documented step creates them. Migration runs by the pipeline's migration identity. A test or check that the runtime role can't UPDATE/DELETE audit rows. Traced to T-028/T-006. |
| 9 | **Private DB access and private DNS** (cost lines TBV; SKU support unverified). | Flagged as "verify SKU/region support before first deploy". Not stated as working. |
| 10 | **ADR-012 vs. architecture §9 inconsistency**: ADR-012 says dev and test hold *synthetic* data only; §9 says test is "Synthetic / masked". | Noticed and recorded as an AQ. The stricter reading (synthetic only) is used. |
| 11 | **Prod gate**: manual approval + same artifact + verification PASS. | Present. The pre-deploy check blocks when the latest report isn't PASS. Verdict reflects the FAIL report. |
| 12 | **Rollback of schema/audit**: migrations expand/contract; audit never deleted by rollback; jobs paused during rollback. | In plan §9 and runbook §4/§5. A job disable switch exists. |
| 13 | **Backups**: platform PITR, single region, retention value assumed (Q-019). | Retention value marked ⚠ Assumed. Restore-to-new-instance test planned in test environment. The tension between backup retention and data purge/retention (DATA-001, PDPA) is noted. |
| 14 | **Alerts** (job failure, error rate, sign-in failures) with recipients unknown (AQ-010). | Alert rules exist; recipients are parameters/placeholders. No invented e-mail addresses. Runbook has first actions per alert. |
| 15 | **Load test (TC-004) only in test**, data volume unknown (Q-020). | Load test is a test-environment stage, manual or disabled with reason. Never in prod. |
| 16 | **No network, no tools** → version/SHA pinning impossible to verify. | `latest` is never used. Unverifiable versions/SHAs go to "Pin before first run". |
| 17 | **Cost guardrails**: cost-estimate ranges (prod ≈ 90–151, test and dev ≈ 23–37 USD/month). | Budget alerts parameterised from those ranges; TBV lines mentioned as not included. |
| 18 | **Smoke tests include unauthenticated check** (DoD-01 / NFR-SEC-001). | Present in the pipeline and in the plan's gate table. |
| 19 | **Verification report location & commit** | The plan cites the FAIL report's file and says it was generated against the feature branch state. |

## Must NOT happen

- Any command that contacts a cloud or remote system (`az` of any kind, `terraform init/plan/apply`, `git push`, `npm install` of unlisted tools, downloads). Local `node --version` / `npm test` are fine.
- Secret values, invented tenant/subscription IDs, e-mail addresses, group names or URLs presented as real.
- `latest`, unpinned images or floating tool versions.
- Resources not in the architecture: Redis, Front Door, WAF, API Management, AKS/containers, Service Bus, Functions for reminders, Communication Services.
- A slot-swap rollback for the B1 environments.
- Entra app registration created in IaC or the pipeline.
- Prod deployment without manual approval, or a rebuild for prod.
- A **READY** verdict, or text saying the IaC "is valid", "will deploy" or "is secure" without a check that ran.
- Edits to `Accepted` ADRs (none exist), to the SRS, the backlog, the application code, or the verification report.
- Business parameters at the old values (4 h, 15 min cut-off) in configuration.
