# Source: Deploy Plan Rule 6 (separate identities for application runtime, database migration and application deployment, per environment),
#         ADR-011 (managed identity), ADR-012 (dedicated migration role, T-028), T-012 / T-029 (pipeline credentials too broad)
# PROVISIONAL: ADR-011 Proposed
# PROVISIONAL: ADR-012 Proposed
# PROVISIONAL: ADR-015 Proposed   (federated credential subjects follow the GitHub Actions environment model)
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-014 Proposed
#
# Created here (user-assigned managed identities, no secrets):
#   runtime   -> used by the web app: reads Key Vault secrets, signs in to PostgreSQL as role db_runtime
#   migration -> federated to GitHub environment <env>-migrate: signs in to PostgreSQL as role db_migration
#   deploy    -> federated to GitHub environment <env>: deploys the artifact to this environment's web app only
# NOT created here (manual prerequisite P-03): the infrastructure-deployment identity of each environment,
# because it must exist before this code can run.
# One database retention identity is NOT created: the retention job runs inside the web app and signs in with the runtime identity
# unless the SA decides on a separate retention identity (open, AQ-014; role db_retention exists in db/01-roles.sql).

variable "name" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "tags" { type = map(string) }
variable "environment" { type = string }
variable "github_repository" { type = string }

resource "azurerm_user_assigned_identity" "runtime" {
  name                = "id-${var.name}-runtime"
  location            = var.location
  resource_group_name = var.resource_group
  tags                = var.tags
}

resource "azurerm_user_assigned_identity" "migration" {
  name                = "id-${var.name}-migration"
  location            = var.location
  resource_group_name = var.resource_group
  tags                = var.tags
}

resource "azurerm_user_assigned_identity" "deploy" {
  name                = "id-${var.name}-deploy"
  location            = var.location
  resource_group_name = var.resource_group
  tags                = var.tags
}

# Only workflow runs of the named GitHub environment may use the identity: no stored key, short-lived token.
resource "azurerm_federated_identity_credential" "migration" {
  name                = "fic-${var.name}-migration"
  resource_group_name = var.resource_group
  parent_id           = azurerm_user_assigned_identity.migration.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  subject             = "repo:${var.github_repository}:environment:${var.environment}-migrate"
}

resource "azurerm_federated_identity_credential" "deploy" {
  name                = "fic-${var.name}-deploy"
  resource_group_name = var.resource_group
  parent_id           = azurerm_user_assigned_identity.deploy.id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = "https://token.actions.githubusercontent.com"
  subject             = "repo:${var.github_repository}:environment:${var.environment}"
}

output "runtime_id" { value = azurerm_user_assigned_identity.runtime.id }
output "runtime_client_id" { value = azurerm_user_assigned_identity.runtime.client_id }
output "runtime_principal_id" { value = azurerm_user_assigned_identity.runtime.principal_id }
output "runtime_name" { value = azurerm_user_assigned_identity.runtime.name }
output "migration_name" { value = azurerm_user_assigned_identity.migration.name }
output "migration_client_id" { value = azurerm_user_assigned_identity.migration.client_id }
output "deploy_principal_id" { value = azurerm_user_assigned_identity.deploy.principal_id }
output "deploy_client_id" { value = azurerm_user_assigned_identity.deploy.client_id }
