# Source: docs/deployment/DEPLOY-PLAN.md section 8 (values the pipeline needs as GitHub environment variables)
# PROVISIONAL: ADR-014 Proposed
# PROVISIONAL: ADR-015 Proposed
# Non-secret identifiers only. Copy them into the GitHub environment variables of the matching environment.

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "web_app_name" {
  value = module.compute.web_app_name
}

output "web_app_default_hostname" {
  value = module.compute.default_hostname
}

output "key_vault_name" {
  value = module.secrets.name
}

output "database_fqdn" {
  value = module.database.fqdn
}

output "runtime_identity_name" {
  description = "Name to create as database role db_runtime principal (db/01-roles.sql)."
  value       = module.identity.runtime_name
}

output "migration_identity_name" {
  value = module.identity.migration_name
}

output "migration_identity_client_id" {
  description = "AZURE_CLIENT_ID of the <env>-migrate GitHub environment."
  value       = module.identity.migration_client_id
}

output "deploy_identity_client_id" {
  description = "AZURE_CLIENT_ID of the <env> GitHub environment (application deployment)."
  value       = module.identity.deploy_client_id
}
