> {{If SRS not Approved, line 1:}} **DRAFT — based on unapproved requirements v{{x.y}}**

# Deployment Plan — {{Project Name}}

| Field | Value |
|---|---|
| Based on | SRS v{{x.y}} ({{status}}); ARCHITECTURE v{{x}}; latest verification: {{verdict, date, commit}} |
| Version | 0.1 |
| Prepared by | {{AI-assisted}} — reviewed by SA: *pending* |
| Date | {{YYYY-MM-DD}} |

## 1. Release-Readiness Verdict

**{{READY / NOT READY}}**

| # | Criterion (checklist §E) | Met? | Evidence / What closes it | Owner |
|---|---|---|---|---|
| 1 | Verification PASS for this commit | | | |
| … | | | | |

## 2. Summary

{{What is deployed where, how, in 3–5 sentences. State which parts are PROVISIONAL and why.}}

## 3. Deployment Drivers

| ID | Source | Requirement on the delivery setup | Where Addressed |
|---|---|---|---|
| DD-01 | {{NFR/DoD/ADR/T-###}} | | {{pipeline stage / IaC file}} |

## 4. Environments

| Environment | Purpose | Tier / Size | Data Rule | Access | Deployed By | Rollback Method |
|---|---|---|---|---|---|---|
| | | | | | | |

**Tier capabilities checked:** {{table: environment → Always On / slots / private networking / backup retention → supported? (source)}}

**Inconsistencies found between architecture documents:** {{list with AQ-###}}

## 5. Pipeline and Gates

```mermaid
flowchart LR
  build --> test --> scan --> deploy_dev --> integ --> deploy_test --> approve --> deploy_prod --> smoke
```

| Stage | Trigger | Identity | Gate / Check | Fails On | Enforces (IDs) | Evidence Produced |
|---|---|---|---|---|---|---|
| | | | | | | |

**Disabled or deferred gates:** {{gate — reason — what enables it}}

## 6. Configuration Matrix

| Setting | dev | test | prod | Source (SRS/ADR ID) | Notes |
|---|---|---|---|---|---|
| {{business parameter}} | | | | {{BRL-###, SRS v{{x.y}}}} | |

## 7. Secrets Inventory (names only)

| Secret | Purpose | Store | Created By | Owner | Rotation |
|---|---|---|---|---|---|
| | | | | | |

## 8. Manual Prerequisites

| # | Prerequisite | Why It Can't Be Automated | Owner | Needed Before | Blocking Question |
|---|---|---|---|---|---|
| 1 | | | | | AQ-### |

## 9. Database Change and Rollback

| Topic | Approach | Verified By |
|---|---|---|
| Migration identity and timing | | |
| Backward compatibility rule | | |
| Rollback per environment | | |
| Restore (last resort) | | |

## 10. Backup, Restore, Monitoring and Cost

| Topic | Setting | Source / Assumption | Test |
|---|---|---|---|
| Backup retention | | | |
| Restore test | | | |
| Alerts → action | | | |
| Budget alert vs. cost estimate | | | |

## 11. Pin Before First Run

| Item | Where | Why It Could Not Be Pinned Now |
|---|---|---|
| | | |

## 12. Validation Performed

| Check | Tool / Version | Command | Result |
|---|---|---|---|
| | | | |

**Not run** (with the command to run in CI): {{list}}

## 13. Provisional Dependencies

| File | Depends On | ADR Status |
|---|---|---|
| | | |

## 14. Deployment Questions

| AQ-ID | Question | Blocking? | Owner |
|---|---|---|---|
| | | | |

## 15. Commands Executed in This Session

{{List every shell command you ran (reads through the file tools don't need listing), or "none that touch a cloud or a remote system".}}
