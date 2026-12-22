# infra/ — Infrastructure as code (Terraform, Azure)

> **Status: PROVISIONAL and NOT VALIDATED.** Written on 2026-11-30 from `docs/architecture/` (all ADRs `Proposed`, ADR-001 blocked by AQ-001) with no Terraform, no provider documentation and no network. Nothing here has been formatted, validated, planned or applied. Read `docs/deployment/DEPLOY-PLAN.md` sections 11 and 12 before you run anything.

Tool choice: ADR-014 (`Proposed`). Pipeline: ADR-015. Artifact: ADR-016.

## Layout

| Path | What it is | Source |
|---|---|---|
| `versions.tf`, `backend.tf` | Provider and (partial) remote-state configuration. Versions are **not pinned** yet | ADR-014 |
| `variables.tf`, `main.tf`, `outputs.tf` | Root module: wires the modules, builds the application settings | ARCHITECTURE section 4 and 9 |
| `modules/network` | VNet, two delegated subnets, private DNS zone (private database access) | ARCHITECTURE section 9, AQ-004 |
| `modules/monitoring` | Log Analytics, Application Insights, action group, alerts (job missed, failed requests, sign-in failures) | ADR-010 |
| `modules/secrets` | Key Vault, **no secret values** | ADR-011 |
| `modules/database` | PostgreSQL Flexible Server, database, `btree_gist` allow-list, diagnostics, delete lock (prod), connection-failure alert | ADR-004, ADR-013 |
| `modules/identity` | User-assigned identities: runtime, migration, application deployment (+ federated credentials) | Rule 6, ADR-012 |
| `modules/compute` | App Service plan, web app, `staging` slot (prod only), diagnostics | ADR-002, ADR-007 |
| `modules/budget` | Budget alert per environment | COST-ESTIMATE |
| `environments/dev.tfvars`, `test.tfvars`, `prod.tfvars` | The only place where environments differ (sizes, switches, values) | COST-ESTIMATE, ARCHITECTURE section 9 |
| `db/01-roles.sql`, `db/02-verify-roles.sql` | Database roles (runtime, migration, retention) and the check that the runtime role cannot change audit rows | T-006, T-028, NFR-SEC-004 |

Every file starts with its source IDs and `PROVISIONAL:` lines. Nothing is created that the architecture does not name (no cache, gateway, WAF, broker, extra region).

## How to review a plan

1. Make sure `docs/deployment/DEPLOY-PLAN.md` section 11 (Pin before first run) is empty, and no `<<` placeholder remains in the `.tfvars` file you are applying. The `infra` workflow refuses to plan or apply otherwise.
2. Run the `infra` workflow (manual dispatch) with `action = plan` for one environment. Read `plan.txt` in the job log.
3. Check against the architecture, not against the code: every resource traces to a header comment; no public access on the database; no secret value; tags present; the prod plan contains the `staging` slot and the delete locks; dev and test do not.
4. Re-run with `action = apply`. Prod apply needs the named approver group. The apply step refuses to run if the plan changed since you reviewed it.
5. After the first apply, copy the outputs (`outputs.tf`) into the GitHub environment variables listed in `.github/workflows/deploy-environment.yml`.

## What must exist beforehand

Manual prerequisites P-01 to P-16 in `docs/deployment/DEPLOY-PLAN.md` section 8. The ones this folder depends on directly: the subscription and region decision (P-01), the remote-state storage (P-02), one infrastructure-deployment identity per environment (P-03), the Entra app registrations and test tenant (P-04), the database administrator group (P-05).

## Deliberately NOT automated

| Item | Why | Owner |
|---|---|---|
| Remote-state storage account and its access | The code cannot create the state it runs on (checklist A) | <<owner to provide: AQ-001>> |
| Infrastructure-deployment identity and its federated credentials | Must exist before this code can run; needs a person with directory rights | <<owner to provide: AQ-008>> |
| Entra app registrations, app roles, test tenant and test users | Customer tenant (AQ-008) | <<owner to provide: AQ-008>> |
| Secret **values** in Key Vault | Rule 2: no secret in code, state or pipeline | <<owner to provide: AQ-008, AQ-010>> |
| Mapping the managed identities to PostgreSQL roles (`db/01-roles.sql`) | Needs the database administrator and an existing schema | <<owner to provide: AQ-014>> |
| Audit trigger and exclusion constraint | They are part of the application's schema migration, not of the infrastructure (ARCHITECTURE section 6). The repository has no schema yet | <<owner to provide: AQ-014>> |
| GitHub repository settings: environments, reviewers, branch rules | Repository administration | <<owner to provide: AQ-003, AQ-010>> |
| Alert recipients, approver group, tags | Names are not known (AQ-010) | <<owner to provide: AQ-010>> |

## Known gaps in this code

- Attribute names, diagnostic categories, metric names and the `azure.extensions` parameter were written from memory and may differ between provider versions. `terraform validate` after pinning is the first check.
- Application settings that the code does not read yet: the application hard-codes its business values today (AQ-018).
- The alert queries need log events that the application does not emit yet (`job.release.completed`, `job.retention.completed`, `auth.signin.failed`): AQ-018.
- One Log Analytics workspace per environment instead of the shared workspace in ADR-010 (AQ-017).
- The remote-state account, the Log Analytics cost per environment and the four TBV lines of COST-ESTIMATE are outside the budget figures.
