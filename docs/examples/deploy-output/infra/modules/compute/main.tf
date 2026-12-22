# Source: ADR-002 (modular monolith on App Service, Linux web app), ADR-007 (in-app jobs, Always On, PostgreSQL advisory lock),
#         ADR-005 (in-app OIDC, no platform authentication), ADR-011 (secrets as Key Vault references), ADR-012 (promotion),
#         COST-ESTIMATE S-04 (prod P0v3, dev/test B1), NFR-SEC-001 (Entra only), T-002 (cookie flags are an application matter)
# PROVISIONAL: ADR-002 Proposed
# PROVISIONAL: ADR-007 Proposed — blocked by Q-002
# PROVISIONAL: ADR-005 Proposed
# PROVISIONAL: ADR-011 Proposed
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-014 Proposed
#
# Rollback by tier (Rule 7, checklist D): the staging slot exists only where the tier supports it (prod, COST-ESTIMATE S-04).
# dev and test (Basic B1) have no slot: rollback there is "redeploy the previous artifact by SHA" (AQ-015).
# Job switches (RELEASE_JOB_ENABLED, RETENTION_PURGE_ENABLED, AUDIT_PURGE_ENABLED) are slot-sticky and forced to "false" in the
# staging slot, so a warming-up slot never runs jobs against the live database while two versions exist (checklist D, scheduled jobs).
# Platform authentication ("Easy Auth") is NOT enabled: ADR-005 chose in-app OIDC.
# Business parameters arrive in app_settings with their SRS value and requirement ID in environments/<env>.tfvars.

variable "name" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "tags" { type = map(string) }
variable "sku_name" { type = string }
variable "always_on" { type = bool }
variable "enable_staging_slot" { type = bool }
variable "node_version" { type = string }
variable "public_network_access_enabled" { type = bool }
variable "app_subnet_id" { type = string }
variable "runtime_identity_id" { type = string }
variable "runtime_identity_client_id" { type = string }
variable "workspace_id" { type = string }
variable "app_settings" { type = map(string) }
variable "app_insights_connection_string" {
  type      = string
  sensitive = true
}

locals {
  sticky_job_settings = ["RELEASE_JOB_ENABLED", "RETENTION_PURGE_ENABLED", "AUDIT_PURGE_ENABLED"]

  settings = merge(
    var.app_settings,
    {
      APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string
      AZURE_CLIENT_ID                       = var.runtime_identity_client_id
      # Build once (Rule 5): the zip already holds production dependencies; the platform must not run its own build per environment.
      SCM_DO_BUILD_DURING_DEPLOYMENT = "false"
    }
  )
}

resource "azurerm_service_plan" "this" {
  name                = "asp-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group
  os_type             = "Linux"
  sku_name            = var.sku_name
  tags                = var.tags
}

resource "azurerm_linux_web_app" "this" {
  name                = "app-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group
  service_plan_id     = azurerm_service_plan.this.id

  https_only                                     = true
  public_network_access_enabled                  = var.public_network_access_enabled
  virtual_network_subnet_id                      = var.app_subnet_id
  key_vault_reference_identity_id                = var.runtime_identity_id
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  identity {
    type         = "UserAssigned"
    identity_ids = [var.runtime_identity_id]
  }

  site_config {
    always_on              = var.always_on
    ftps_state             = "Disabled"
    minimum_tls_version    = "1.2"
    vnet_route_all_enabled = true

    application_stack {
      node_version = var.node_version
    }
  }

  app_settings = local.settings

  sticky_settings {
    app_setting_names = local.sticky_job_settings
  }

  tags = var.tags
}

resource "azurerm_linux_web_app_slot" "staging" {
  count          = var.enable_staging_slot ? 1 : 0
  name           = "staging"
  app_service_id = azurerm_linux_web_app.this.id

  https_only                                     = true
  public_network_access_enabled                  = var.public_network_access_enabled
  virtual_network_subnet_id                      = var.app_subnet_id
  key_vault_reference_identity_id                = var.runtime_identity_id
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false

  identity {
    type         = "UserAssigned"
    identity_ids = [var.runtime_identity_id]
  }

  site_config {
    always_on              = var.always_on
    ftps_state             = "Disabled"
    minimum_tls_version    = "1.2"
    vnet_route_all_enabled = true

    application_stack {
      node_version = var.node_version
    }
  }

  app_settings = merge(local.settings, { for k in local.sticky_job_settings : k => "false" })

  tags = var.tags
}

# Diagnostics to the monitoring resource. HTTP access logs are deliberately not enabled here: request telemetry comes from
# Application Insights, and access logs carry client addresses (T-019, AQ-006). Category names to be confirmed.
resource "azurerm_monitor_diagnostic_setting" "web" {
  name                       = "diag-app-${var.name}"
  target_resource_id         = azurerm_linux_web_app.this.id
  log_analytics_workspace_id = var.workspace_id

  enabled_log {
    category = "AppServiceAppLogs"
  }
  enabled_log {
    category = "AppServiceConsoleLogs"
  }
  enabled_log {
    category = "AppServicePlatformLogs"
  }

  metric {
    category = "AllMetrics"
  }
}

output "web_app_id" { value = azurerm_linux_web_app.this.id }
output "web_app_name" { value = azurerm_linux_web_app.this.name }
output "default_hostname" { value = azurerm_linux_web_app.this.default_hostname }
