# ADR-016: Build artifact and registry

| Field | Value |
|---|---|
| Status | Proposed |
| Date | 2026-11-30 |
| Drivers | ADR-002 (one deployable on App Service, no container), ADR-012 (build once, promote the same artifact), ADR-015 (pipeline tool), rollback design (redeploy a previous artifact by SHA) |
| Supersedes | — |

## Context

The architecture deploys one modular monolith as a Linux web app on App Service (ADR-002 Option A; ADR-001 describes it as a container-free web app). No container image is built, so no container registry is needed. The artifact is a zip package of the application, identified by the commit SHA, built once and deployed unchanged to dev, test and prod. The rollback procedure redeploys a chosen earlier artifact by SHA, so earlier artifacts must still exist when a rollback is needed. The architecture contains no storage account for build output, and adding one needs a driver (Deploy Plan Rule 3).

## Options

| Criterion | Option A: Pipeline artifact store of the pipeline tool, with an explicit retention setting | Option B: Release asset per commit SHA in the repository host | Option C: Blob container in the Azure subscription |
|---|---|---|---|
| New Azure resource | None | None | Yes: storage account (no driver ID, not in COST-ESTIMATE) |
| Artifact identified by SHA | Yes (name contains SHA) | Yes (tag = SHA) | Yes |
| Survives longer than a retention window | No: expires after the retention setting | Yes, until deleted | Yes, with lifecycle rules |
| Extra write permission in the pipeline | None | Needs permission to create releases | Storage write role |
| Operating effort | Low | Low–Med (tag clutter) | Med |
| Cost tier | $ | $ | $ (small) |
| Lock-in | Med | Med | Low |
| Delivery effort | Low | Med | Med |

## Recommendation

**Option A**, with `retention-days` set explicitly through the repository variable `ARTIFACT_RETENTION_DAYS` (no default is written; the value must cover the longest rollback window the operator wants, which is not stated: AQ-019). Application image registry: **not applicable** (no image).

**Revisit if:** a rollback target older than the retention window is needed (move to Option B), or the customer wants build output inside the subscription (Option C, needs an AQ for a new resource).

## Consequences

- Positive: no new resource; simple.
- Negative / risks: a rollback to a SHA whose artifact has expired is impossible without rebuilding, and rebuilding is not the same artifact (Rule 5). The rollback workflow fails with a clear message instead of rebuilding.
- Follow-up: AQ-019.
