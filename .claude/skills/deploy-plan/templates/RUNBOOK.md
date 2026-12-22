> {{If SRS not Approved, line 1:}} **DRAFT — based on unapproved requirements v{{x.y}}**

# Operations Runbook — {{Project Name}}

| Field | Value |
|---|---|
| Applies to | {{release / environment}} |
| Last reviewed | {{YYYY-MM-DD}} |
| Operator / on-call | {{<<owner to provide: AQ-###>>}} |

## 1. Quick Reference

| Need | Where |
|---|---|
| Deploy | §3 |
| Roll back | §4 |
| Alert fired | §6 |
| Restore data | §8 |
| Who to call | §12 |

## 2. System at a Glance

{{One paragraph and a table of components, where they run, and what each depends on.}}

## 3. Routine Deployment

1. **Before:** {{checks: verification PASS for the commit, approval recorded, change window, no active incident}}
2. **Run:** {{how the pipeline is started, who approves}}
3. **Verify:** {{smoke test results to look at, dashboards}}
4. **After:** {{record SHA, notify}}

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
| | | | | |

**Before any rollback:** {{pause scheduled jobs using the documented switch}}. **After:** {{re-enable, smoke test}}.

## 5. Scheduled Jobs

| Job | Schedule / Trigger | Safe to Re-run? | Disable Switch | Failure Action |
|---|---|---|---|---|

## 6. Alerts

| Alert | Meaning | First Three Actions | Escalate To |
|---|---|---|---|

## 7. Common Problems

| Symptom | Likely Cause | Check | Fix |
|---|---|---|---|

## 8. Backup and Restore

| Item | Procedure |
|---|---|
| Backup schedule and retention | |
| Restore to a new instance | |
| Verify after restore | |
| Data-loss window and consequences (e.g. retention rules, audit) | |
| Restore drill (frequency, last done) | |

## 9. Secrets and Access

| Task | Procedure | Frequency |
|---|---|---|
| Rotate {{secret name}} | | |
| Access review | | |
| Revoke a leaver | | |

## 10. Incident Handling

1. Detect → 2. Triage severity → 3. Contain → 4. Communicate → 5. Fix or roll back → 6. Review.

| Severity | Definition | Response Target | Notify |
|---|---|---|---|
| {{values only if the SRS gives them; otherwise <<owner to provide: AQ-###>>}} | | | |

## 11. Change Log

| Date | Change | By |
|---|---|---|

## 12. Contacts

| Role | Name | Channel |
|---|---|---|
| {{placeholders only}} | | |
