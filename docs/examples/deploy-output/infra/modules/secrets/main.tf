# Source: ADR-011 (Key Vault + managed identity, one vault per environment), ARCHITECTURE section 4 (Key Vault, Standard), section 9,
#         T-021 / T-029 (secrets in code or pipeline), Q-018 (secrets management)
# PROVISIONAL: ADR-011 Proposed
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-014 Proposed
#
# The vault is created WITHOUT any secret value. Secret names expected by the application (names only):
#   entra-client-secret    (omit if a certificate or federated credential is used: AQ-008)
#   session-encryption-key
# Values are set by the secret owner (docs/deployment/DEPLOY-PLAN.md section 7), never by this code or the pipeline.
# Access is by Azure RBAC; the runtime identity gets "Key Vault Secrets User" in the root module (get/list secrets only).

variable "name" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "tags" { type = map(string) }
variable "tenant_id" { type = string }
variable "purge_protection_enabled" { type = bool }
variable "delete_lock_enabled" { type = bool }
variable "workspace_id" { type = string }

locals {
  # Key Vault names: 3-24 characters. Shorten name_suffix or project_code if validation fails.
  vault_name = "kv-${var.name}"
}

resource "azurerm_key_vault" "this" {
  name                          = local.vault_name
  location                      = var.location
  resource_group_name           = var.resource_group
  tenant_id                     = var.tenant_id
  sku_name                      = "standard"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = var.purge_protection_enabled
  soft_delete_retention_days    = 90
  public_network_access_enabled = true # assumed with AQ-004; vault reachable by the web app and the secret owner
  tags                          = var.tags
}

resource "azurerm_management_lock" "vault" {
  count      = var.delete_lock_enabled ? 1 : 0
  name       = "lock-${local.vault_name}"
  scope      = azurerm_key_vault.this.id
  lock_level = "CanNotDelete"
  notes      = "Prod data resource. Remove through a reviewed change only."
}

resource "azurerm_monitor_diagnostic_setting" "vault" {
  name                       = "diag-${local.vault_name}"
  target_resource_id         = azurerm_key_vault.this.id
  log_analytics_workspace_id = var.workspace_id

  enabled_log {
    category_group = "audit"
  }

  metric {
    category = "AllMetrics"
  }
}

output "id" { value = azurerm_key_vault.this.id }
output "name" { value = azurerm_key_vault.this.name }
