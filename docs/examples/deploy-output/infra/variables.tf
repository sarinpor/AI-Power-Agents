# Source: ARCHITECTURE section 9 (deployment view), COST-ESTIMATE section 2, ADR-001, 004, 007, 010, 011, 012, 013
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-014 Proposed
# PROVISIONAL: ADR-007 Proposed — blocked by Q-002
#
# Per-environment values live in environments/<env>.tfvars. Values written as <<owner to provide: ...>>
# are placeholders: the apply workflow refuses to run while any "<<" remains in the tfvars file.

variable "project_code" {
  description = "Project code from the SRS document control (PRJ-DEMO), lower case, used in names and tags."
  type        = string
}

variable "environment" {
  description = "dev, test or prod (ADR-012)."
  type        = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "location" {
  description = "Azure region. southeastasia is assumed (ADR-001, AQ-002)."
  type        = string
}

variable "name_suffix" {
  description = "Optional suffix to make globally unique names (web app host name, Key Vault, PostgreSQL server) unique. Owner to choose, may stay empty."
  type        = string
  default     = ""
}

# ---- Tags (checklist A: project, environment, owner, cost centre) ----
variable "owner_tag" {
  description = "Owner of the resources. <<owner to provide: AQ-010>>"
  type        = string
}

variable "cost_centre_tag" {
  description = "Cost centre. <<owner to provide: AQ-010>>"
  type        = string
}

# ---- Identity tenant and application registration (AQ-008) ----
variable "tenant_id" {
  description = "Entra tenant id. <<owner to provide: AQ-008>>"
  type        = string
}

variable "entra_client_id" {
  description = "Client id of this environment's Entra app registration (created by the customer, AQ-008). <<owner to provide: AQ-008>>"
  type        = string
}

variable "github_repository" {
  description = "owner/name of the repository whose workflows may use the federated identities. <<owner to provide: AQ-003>>"
  type        = string
}

# ---- Network (ARCHITECTURE section 9, AQ-004) ----
variable "vnet_cidr" {
  type = string
}
variable "app_subnet_cidr" {
  type = string
}
variable "db_subnet_cidr" {
  type = string
}
variable "public_network_access_enabled" {
  description = "Public HTTPS endpoint for the web app, protected by Entra sign-in. Assumed true (AQ-004)."
  type        = bool
}

# ---- Compute (ADR-002, ADR-007, COST-ESTIMATE S-04) ----
variable "app_service_sku" {
  description = "App Service plan SKU. dev/test B1, prod P0v3 (COST-ESTIMATE S-04)."
  type        = string
}
variable "always_on" {
  description = "Always On is required for the in-process jobs (ADR-007)."
  type        = bool
}
variable "enable_staging_slot" {
  description = "Deployment slot for slot-swap deploy and rollback. Only where the tier supports it (prod P0v3)."
  type        = bool
}
variable "node_version" {
  description = "App Service runtime stack for Node.js. Platform offers major-version stacks only; detected stack is Node.js 22 (CLAUDE.md), assumed under AQ-003."
  type        = string
}

# ---- Database (ADR-004, ADR-013, COST-ESTIMATE S-02, S-03) ----
variable "postgres_version" {
  description = "PostgreSQL major version. PIN BEFORE FIRST RUN: no ADR states it."
  type        = string
}
variable "db_sku_name" {
  type = string
}
variable "db_storage_mb" {
  type = number
}
variable "backup_retention_days" {
  description = "Platform PITR window. Assumed (ADR-013, Q-019)."
  type        = number
}
variable "db_entra_admin_object_id" {
  description = "Object id of the Entra group that administers the database (runs db/01-roles.sql). <<owner to provide: AQ-008>>"
  type        = string
}
variable "db_entra_admin_name" {
  description = "Display name of that group. <<owner to provide: AQ-008>>"
  type        = string
}
variable "delete_locks_enabled" {
  description = "CanNotDelete lock on data resources (prod)."
  type        = bool
}
variable "key_vault_purge_protection_enabled" {
  type = bool
}

# ---- Monitoring and cost (ADR-010, COST-ESTIMATE section 3) ----
variable "log_retention_days" {
  description = "Log Analytics retention. No NFR gives a value (AQ-006): assumed."
  type        = number
}
variable "alert_receivers" {
  description = "Alert and budget recipients. <<owner to provide: AQ-010>>"
  type = list(object({
    name  = string
    email = string
  }))
}
variable "alert_thresholds" {
  description = "PROPOSED starting values; no NFR gives numbers (AQ-006, AQ-007, AQ-010). Owner to confirm."
  type = object({
    failed_requests_count_per_5min = number
    signin_failures_count_per_15min = number
    db_failed_connections_per_5min  = number
  })
}
variable "job_heartbeats" {
  description = "Expected completion events of the scheduled jobs and the window after which a missing event raises an alert (BRL-004, T-023, ADR-007)."
  type = map(object({
    event  = string
    window = string
  }))
}
variable "budget_amount" {
  description = "Monthly budget for this environment: the Expected total of COST-ESTIMATE section 3 (billing currency of the subscription applies, estimate is in USD)."
  type        = number
}
variable "budget_start_date" {
  description = "First day of a month, RFC 3339."
  type        = string
}

# ---- Application settings ----
variable "business_parameters" {
  description = "Business parameters copied into configuration. Must equal the current SRS (v0.4). Source ID in environments/*.tfvars."
  type        = map(string)
}
variable "feature_flags" {
  description = "Feature flags. Safe default = off for anything irreversible (checklist A)."
  type        = map(string)
}
variable "platform_settings" {
  description = "Other non-secret runtime settings (time zone, job interval, sign-in timeout)."
  type        = map(string)
}
