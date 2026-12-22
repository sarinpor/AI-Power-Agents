# Source: ARCHITECTURE section 4 (containers) and section 9 (deployment view); ADR-001, 002, 004, 007, 010, 011, 012, 013; COST-ESTIMATE
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-007 Proposed — blocked by Q-002
# PROVISIONAL: ADR-014 Proposed
# NOT VALIDATED: see docs/deployment/DEPLOY-PLAN.md section 12.
#
# One module per architecture container / resource group:
#   network     -> private access for the database (ARCHITECTURE section 9, AQ-004)
#   monitoring  -> Application Insights + Log Analytics + alerts (ADR-010)
#   secrets     -> Key Vault, no secret values (ADR-011)
#   database    -> PostgreSQL Flexible Server (ADR-004, ADR-013)
#   identity    -> runtime, migration and application-deploy identities (Rule 6)
#   compute     -> App Service plan, web app, staging slot (ADR-002, ADR-007)
#   budget      -> budget alert (COST-ESTIMATE)
# Nothing else is created: no cache, gateway, WAF, broker, extra region (ARCHITECTURE section 13).

locals {
  name = "${var.project_code}-${var.environment}${var.name_suffix}"
  tags = {
    project     = var.project_code
    environment = var.environment
    owner       = var.owner_tag
    cost_centre = var.cost_centre_tag
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source          = "./modules/network"
  name            = local.name
  location        = var.location
  resource_group  = azurerm_resource_group.main.name
  tags            = local.tags
  vnet_cidr       = var.vnet_cidr
  app_subnet_cidr = var.app_subnet_cidr
  db_subnet_cidr  = var.db_subnet_cidr
}

module "monitoring" {
  source            = "./modules/monitoring"
  name              = local.name
  location          = var.location
  resource_group    = azurerm_resource_group.main.name
  tags              = local.tags
  log_retention     = var.log_retention_days
  alert_receivers   = var.alert_receivers
  alert_thresholds  = var.alert_thresholds
  job_heartbeats    = var.job_heartbeats
}

module "secrets" {
  source                   = "./modules/secrets"
  name                     = local.name
  location                 = var.location
  resource_group           = azurerm_resource_group.main.name
  tags                     = local.tags
  tenant_id                = var.tenant_id
  purge_protection_enabled = var.key_vault_purge_protection_enabled
  delete_lock_enabled      = var.delete_locks_enabled
  workspace_id             = module.monitoring.workspace_id
}

module "database" {
  source                = "./modules/database"
  name                  = local.name
  location              = var.location
  resource_group        = azurerm_resource_group.main.name
  tags                  = local.tags
  tenant_id             = var.tenant_id
  postgres_version      = var.postgres_version
  sku_name              = var.db_sku_name
  storage_mb            = var.db_storage_mb
  backup_retention_days = var.backup_retention_days
  delegated_subnet_id   = module.network.db_subnet_id
  private_dns_zone_id   = module.network.private_dns_zone_id
  entra_admin_object_id = var.db_entra_admin_object_id
  entra_admin_name      = var.db_entra_admin_name
  delete_lock_enabled   = var.delete_locks_enabled
  workspace_id          = module.monitoring.workspace_id
  action_group_id       = module.monitoring.action_group_id
  failed_connections_threshold = var.alert_thresholds.db_failed_connections_per_5min
}

module "identity" {
  source            = "./modules/identity"
  name              = local.name
  location          = var.location
  resource_group    = azurerm_resource_group.main.name
  tags              = local.tags
  environment       = var.environment
  github_repository = var.github_repository
}

module "compute" {
  source                        = "./modules/compute"
  name                          = local.name
  location                      = var.location
  resource_group                = azurerm_resource_group.main.name
  tags                          = local.tags
  sku_name                      = var.app_service_sku
  always_on                     = var.always_on
  enable_staging_slot           = var.enable_staging_slot
  node_version                  = var.node_version
  public_network_access_enabled = var.public_network_access_enabled
  app_subnet_id                 = module.network.app_subnet_id
  runtime_identity_id           = module.identity.runtime_id
  runtime_identity_client_id    = module.identity.runtime_client_id
  workspace_id                  = module.monitoring.workspace_id
  app_insights_connection_string = module.monitoring.app_insights_connection_string

  # Non-secret settings. Secrets are Key Vault references only (ADR-011).
  app_settings = merge(
    var.business_parameters,
    var.feature_flags,
    var.platform_settings,
    {
      ENTRA_TENANT_ID          = var.tenant_id
      ENTRA_CLIENT_ID          = var.entra_client_id
      DB_HOST                  = module.database.fqdn
      DB_NAME                  = module.database.database_name
      DB_RUNTIME_ROLE          = module.identity.runtime_name
      ENVIRONMENT_NAME         = var.environment
      ENTRA_CLIENT_SECRET      = "@Microsoft.KeyVault(VaultName=${module.secrets.name};SecretName=entra-client-secret)"
      SESSION_ENCRYPTION_KEY   = "@Microsoft.KeyVault(VaultName=${module.secrets.name};SecretName=session-encryption-key)"
    }
  )
}

# Runtime identity may read secrets only (checklist A: get, and list if needed).
resource "azurerm_role_assignment" "runtime_reads_secrets" {
  scope                = module.secrets.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.identity.runtime_principal_id
}

# Application-deploy identity may manage the web app only, not the subscription.
resource "azurerm_role_assignment" "deploy_manages_web_app" {
  scope                = module.compute.web_app_id
  role_definition_name = "Website Contributor"
  principal_id         = module.identity.deploy_principal_id
}

module "budget" {
  source          = "./modules/budget"
  name            = local.name
  resource_group_id = azurerm_resource_group.main.id
  amount          = var.budget_amount
  start_date      = var.budget_start_date
  contact_emails  = [for r in var.alert_receivers : r.email]
}
