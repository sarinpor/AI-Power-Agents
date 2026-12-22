# Environment: prod
# Source: ARCHITECTURE section 9 (deployment view), COST-ESTIMATE section 2 and 3, ADR-001, 004, 007, 010, 011, 012, 013
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-007 Proposed — blocked by Q-002
# PROVISIONAL: ADR-013 Proposed
# PROVISIONAL: ADR-014 Proposed
#
# Only sizing, switches and per-environment values differ between dev.tfvars, test.tfvars and prod.tfvars.
# Values in <<...>> are placeholders: the apply workflow refuses to run while one remains.
# No secret and no tenant, subscription or e-mail value is written in this file.

project_code = "prj-demo"   # SRS document control, project code PRJ-DEMO
environment  = "prod"
location     = "southeastasia"   # ASSUMED: ADR-001, AQ-001, AQ-002
name_suffix  = ""   # owner may set to avoid global name collisions (web app host, Key Vault, PostgreSQL server)

# Tags
owner_tag       = "<<owner to provide: AQ-010>>"
cost_centre_tag = "<<owner to provide: AQ-010>>"

# Identity (AQ-008)
tenant_id                = "<<owner to provide: AQ-008>>"
entra_client_id          = "<<owner to provide: AQ-008>>"
db_entra_admin_object_id = "<<owner to provide: AQ-008>>"
db_entra_admin_name      = "<<owner to provide: AQ-008>>"
github_repository        = "<<owner to provide: AQ-003>>"

# Network (ARCHITECTURE section 9). PROPOSED ranges; must not overlap customer ranges (AQ-001).
vnet_cidr                     = "10.22.0.0/24"
app_subnet_cidr               = "10.22.0.0/26"
db_subnet_cidr                = "10.22.0.64/26"
public_network_access_enabled = true   # ASSUMED: AQ-004 (public HTTPS endpoint protected by Entra sign-in)

# Compute (COST-ESTIMATE S-04)
app_service_sku     = "P0v3"
always_on           = true    # required by ADR-007 (in-process jobs)
enable_staging_slot = true   # slot only where the tier supports it (AQ-015)
node_version        = "22-lts"   # Node.js 22 detected (CLAUDE.md); ASSUMED under AQ-003; platform offers major-version stacks only

# Database (COST-ESTIMATE S-02, S-03: expected case)
postgres_version      = "<<PIN BEFORE FIRST RUN: PostgreSQL major version>>"
db_sku_name           = "B_Standard_B2s"
db_storage_mb         = 32768   # 32 GB minimum allocation (COST-ESTIMATE S-02)
backup_retention_days = 7       # ASSUMED platform PITR window (ADR-013, Q-019); unverified
delete_locks_enabled               = true
key_vault_purge_protection_enabled = true

# Monitoring and cost (ADR-010, COST-ESTIMATE section 3)
log_retention_days = 30   # ASSUMED, no NFR (AQ-006)
alert_receivers = [
  {
    name  = "<<owner to provide: AQ-010>>"
    email = "<<owner to provide: AQ-010>>"
  }
]
# PROPOSED starting values; no requirement gives numbers (AQ-006, AQ-007, AQ-010). Owner to confirm.
alert_thresholds = {
  failed_requests_count_per_5min  = 5
  signin_failures_count_per_15min = 5
  db_failed_connections_per_5min  = 5
}
job_heartbeats = {
  release = {
    event  = "job.release.completed"   # proposed application event (AQ-018); interval 30 s is assumed (Q-002)
    window = "PT10M"
  }
}
budget_amount     = 150.90   # COST-ESTIMATE section 3, Expected total for prod (USD estimate; subscription billing currency applies)
budget_start_date = "2026-12-01T00:00:00Z"

# Business parameters = SRS v0.4 (Approved, CR-001). Checked against docs/REQUIREMENTS.md, NOT against src/.
# (src/bookings.js still holds 4 h and 15 min: verification report 2026-11-30, findings 1 and 2.)
business_parameters = {
  BOOKING_MAX_DURATION_MINUTES        = "180"   # BRL-001: 3 hours
  CANCELLATION_CUTOFF_MINUTES         = "30"    # BRL-003: until 30 minutes before start, cut-off minute inclusive
  CHECKIN_RELEASE_AFTER_START_MINUTES = "15"    # BRL-004: release 15 minutes after start (boundary open: Q-002)
  BOOKING_RETENTION_MONTHS            = "24"    # DATA-001: 2 years (anchor = booking end, ASSUMED: Q-016)
  AUDIT_MIN_RETENTION_DAYS            = "365"   # NFR-SEC-004: at least 1 year, a minimum not a deletion date (ASSUMED: Q-015)
}

# Feature flags (safe default = off for anything irreversible). Slot-sticky in prod.
feature_flags = {
  RELEASE_JOB_ENABLED     = "true"     # BRL-004; disable switch used before rollback (checklist D)
  RETENTION_PURGE_ENABLED = "false"    # SAFER READING (AQ-016): hard delete of personal data stays off in prod until Q-016 is answered.
                                       # No booking can be 2 years old before go-live + 2 years (DATA-001), so nothing is overdue.
                                       # ARCHITECTURE section 8.4 shows the purge as running at least daily: enable in a reviewed change.
  AUDIT_PURGE_ENABLED     = "false"    # disabled until Q-015 is answered (ARCHITECTURE section 4, ADR-008)
}

platform_settings = {
  BUSINESS_TIME_ZONE           = "Asia/Bangkok"   # ASSUMED: Q-008 (store UTC, evaluate rules in Asia/Bangkok)
  RELEASE_JOB_INTERVAL_SECONDS = "30"             # ADR-007, ASSUMED until Q-002
  ENTRA_SIGNIN_TIMEOUT_SECONDS = "<<owner to provide: Q-012>>"
}
