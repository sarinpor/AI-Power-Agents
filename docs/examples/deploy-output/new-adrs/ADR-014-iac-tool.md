# ADR-014: Infrastructure-as-code tool

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | ADR-012 (infrastructure as code, "Bicep or Terraform, tooling per AQ-003"), ADR-001 (Azure, Proposed — blocked by AQ-001), DR-14 (single region), Rule "least privilege per environment" (Deploy Plan) |
| Supersedes | — |

## Context

ADR-012 requires the three environments to be built from code and leaves the tool open (AQ-003: no mandated stack or tooling; no CON). No IaC folder or existing pipeline exists in the repository. The platform is Azure (ADR-001, still Proposed). One operator is likely (AQ-010), so the tool must be easy to review and must not need extra services to run. The delivery session that produced the first version of this code had no access to provider documentation and no network, which matters for how versions can be pinned (see Consequences).

## Options

| Criterion | Option A: Terraform with the `azurerm` provider | Option B: Bicep | Option C: Azure CLI scripts |
|---|---|---|---|
| Reviewable change preview before apply | Yes: `plan` output attached to the change | Yes: `what-if` | No |
| State to manage | Yes: remote state (storage account, locking) needs a one-time bootstrap | No state: Azure Resource Manager is the state | None, but no drift view |
| Version pinning rule (Rule 9) | Provider and CLI versions are pinned in one place, and a lock file records exact provider builds | Every resource needs an API version in the file itself, so unverified versions would have to be guessed in many places | Many CLI flags that change by version |
| Static scanners for the IaC scan gate | Wide choice (for example Checkov, Trivy config) | Fewer choices, mostly through the compiled template | Hard |
| Azure-only | Provider is Azure-specific, but the tool is not | Yes, Azure-only | Yes |
| Operating effort | Low–Med (state bootstrap, state access) | Low | Med (idempotence by hand) |
| Cost tier | $ (state storage cents per month, not in COST-ESTIMATE) | $ | $ |
| Lock-in | Low–Med | Med (Azure-only) | Low |
| Delivery effort | Med | Low–Med | High |

## Recommendation

**Option A (Terraform, `azurerm`).** It gives a reviewable plan, a scanner ecosystem for the IaC gate, and a single place to pin versions. Bicep (Option B) is a good alternative if the customer prefers an Azure-only tool and no state file; if so, ADR-014 is superseded and `infra/` is rewritten (the module split and parameter files stay the same).

**Revisit if:** the customer mandates Bicep, another tool or a landing-zone module set (AQ-001, AQ-003), or the state bootstrap is not acceptable to the customer's cloud team.

## Consequences

- Positive: plan-based review; a consistent module-per-container layout; scanner support.
- Negative / risks: a remote-state storage account and its access are a new, **non-architecture** resource that must exist before the first run. It is a documented bootstrap step (manual prerequisite), not created by this code. Its cost and owner are not in COST-ESTIMATE (AQ-021).
- The Terraform CLI version, the `azurerm` provider version and the lock file are **not pinned yet**: they could not be verified in the authoring session. They are listed under "Pin before first run" in the deployment plan. Attribute names in the first version were written without provider documentation and have not been validated by a tool.
- Follow-up: AQ-001, AQ-003.
