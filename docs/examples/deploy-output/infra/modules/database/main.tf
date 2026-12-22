# Source: ADR-004 (PostgreSQL Flexible Server, btree_gist for the exclusion constraint), ADR-013 (platform PITR, single region, no geo-redundancy),
#         ADR-008 / T-006 / T-028 (separate database roles: see infra/db/01-roles.sql), ARCHITECTURE section 6 and 9,
#         DR-06 (BRL-002), DR-14 (Q-019), COST-ESTIMATE S-02 / S-03, T-021 (encryption, no public access)
# PROVISIONAL: ADR-004 Proposed
# PROVISIONAL: ADR-013 Proposed
# PROVISIONAL: ADR-008 Proposed
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-014 Proposed
#
# Encryption at rest and TLS in transit are the platform defaults (Q-019 open, no NFR). Public network access is disabled.
# High availability, zone redundancy and geo-redundant backup are NOT configured: no driver (ARCHITECTURE section 13, Q-019).
# Password authentication is disabled: the application and the pipeline use Entra identities, so no database password exists.
# ASSUMPTION flagged for ADR-013: backup_retention_days is the platform PITR window, not a customer RPO.

variable "name" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "tags" { type = map(string) }
variable "tenant_id" { type = string }
variable "postgres_version" { type = string }
variable "sku_name" { type = string }
variable "storage_mb" { type = number }
variable "backup_retention_days" { type = number }
variable "delegated_subnet_id" { type = string }
variable "private_dns_zone_id" { type = string }
variable "entra_admin_object_id" { type = string }
variable "entra_admin_name" { type = string }
variable "delete_lock_enabled" { type = bool }
variable "workspace_id" { type = string }
variable "action_group_id" { type = string }
variable "failed_connections_threshold" { type = number }

locals {
  server_name = "psql-${var.name}"
}

resource "azurerm_postgresql_flexible_server" "this" {
  name                = local.server_name
  location            = var.location
  resource_group_name = var.resource_group
  version             = var.postgres_version
  sku_name            = var.sku_name
  storage_mb          = var.storage_mb

  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = false

  delegated_subnet_id           = var.delegated_subnet_id
  private_dns_zone_id           = var.private_dns_zone_id
  public_network_access_enabled = false

  authentication {
    active_directory_auth_enabled = true
    password_auth_enabled         = false
    tenant_id                     = var.tenant_id
  }

  tags = var.tags
}

# btree_gist is required by the exclusion constraint of ADR-004 / ADR-006 (TC-009). The parameter name and the
# accepted value must be confirmed against provider/platform documentation before the first run (plan section 11).
resource "azurerm_postgresql_flexible_server_configuration" "extensions" {
  name      = "azure.extensions"
  server_id = azurerm_postgresql_flexible_server.this.id
  value     = "BTREE_GIST"
}

resource "azurerm_postgresql_flexible_server_configuration" "require_tls" {
  name      = "require_secure_transport"
  server_id = azurerm_postgresql_flexible_server.this.id
  value     = "on"
}

resource "azurerm_postgresql_flexible_server_database" "app" {
  name      = "roombooking"
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}

# Administrator for database provisioning (runs db/01-roles.sql). A group is preferred over a person (AQ-008).
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "admin" {
  server_name         = azurerm_postgresql_flexible_server.this.name
  resource_group_name = var.resource_group
  tenant_id           = var.tenant_id
  object_id           = var.entra_admin_object_id
  principal_name      = var.entra_admin_name
  principal_type      = "Group"
}

resource "azurerm_management_lock" "db" {
  count      = var.delete_lock_enabled ? 1 : 0
  name       = "lock-${local.server_name}"
  scope      = azurerm_postgresql_flexible_server.this.id
  lock_level = "CanNotDelete"
  notes      = "Prod data resource (checklist A). Remove through a reviewed change only. Restore goes to a NEW server (checklist D)."
}

resource "azurerm_monitor_diagnostic_setting" "db" {
  name                       = "diag-${local.server_name}"
  target_resource_id         = azurerm_postgresql_flexible_server.this.id
  log_analytics_workspace_id = var.workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  metric {
    category = "AllMetrics"
  }
}

# Alert 4: database connection failures (ADR-010, T-025). Metric name to be confirmed against documentation.
resource "azurerm_monitor_metric_alert" "db_connections_failed" {
  name                = "alert-${var.name}-db-connections-failed"
  resource_group_name = var.resource_group
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Failed database connections above threshold (ADR-010, T-025)."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.DBforPostgreSQL/flexibleServers"
    metric_name      = "connections_failed"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = var.failed_connections_threshold
  }

  action {
    action_group_id = var.action_group_id
  }
}

output "fqdn" { value = azurerm_postgresql_flexible_server.this.fqdn }
output "database_name" { value = azurerm_postgresql_flexible_server_database.app.name }
output "id" { value = azurerm_postgresql_flexible_server.this.id }
