# ADR-015: Pipeline (CI/CD) tool

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | ADR-012 (one pipeline, approval gate before prod, same artifact promoted), T-012 and T-029 (tampered build, broad pipeline credentials), DoD-01..03 (gates), AQ-003 (source control and pipeline tool unknown) |
| Supersedes | — |

## Context

ADR-012 defines the stages and says the customer's source-control and pipeline tooling are unknown (AQ-003). The project folder is not a Git repository and has no remote, no pipeline file and no CI configuration (verification report, DoD gap, 2026-11-30). A tool must be chosen so that the pipeline can be written. The pipeline must sign in to Azure with short-lived federated credentials, one identity per environment, and must support a manual approval by a named group before prod.

## Options

| Criterion | Option A: GitHub Actions | Option B: Azure Pipelines (Azure DevOps) | Option C: Customer's existing CI (for example Jenkins, GitLab CI) |
|---|---|---|---|
| Federated (OIDC) sign-in to Azure, no stored key | Yes, per GitHub environment | Yes, through workload identity service connections | Depends on the tool |
| Manual approval by a named group before prod | Environment required reviewers (availability for private repositories depends on the account plan: not verified) | Environment approvals and checks | Depends |
| Same artifact promoted | Artifact by commit SHA | Pipeline artifact | Depends |
| Native code and secret scanning options | Yes (code scanning, secret scanning) | Via marketplace extensions | Depends |
| Third-party steps to pin | Yes, by commit SHA (not verifiable offline) | Yes, by extension version | Depends |
| Operating effort | Low | Low | Unknown |
| Cost tier | $ (CI minutes not in COST-ESTIMATE, AQ-003) | $ | Unknown |
| Lock-in | Med | Med | Unknown |
| Delivery effort | Low | Low–Med | Unknown |

## Recommendation

**Option A (GitHub Actions)**, written under `.github/workflows/`, because it needs no extra service, supports per-environment federated identities and approvals, and the customer's tooling is not mandated (AQ-003). This is a **proposal**: if AQ-003 is answered with Azure DevOps or a customer CI, the stage design in `docs/deployment/DEPLOY-PLAN.md` carries over and only the syntax changes.

**Revisit if:** AQ-003 names a different tool, the customer's account plan does not provide environment approvals, or a security team requires a self-hosted runner (see also AQ-014: reaching the private database).

## Consequences

- Positive: one repository holds code, infrastructure and pipeline; short-lived credentials; approval gate before prod.
- Negative / risks: all `uses:` references to third-party actions are left as `<<PIN-SHA-…>>` markers because commit SHAs could not be verified in the authoring session. The workflows cannot run until they are replaced (GitHub cannot resolve an action with a marker as its reference, and the version markers for the scanners fail their jobs). The runner image is read from a repository variable, not written as a floating label.
- Follow-up: AQ-003, AQ-010 (approver group), AQ-014.
