# Source: ADR-014 (IaC tool), checklist section A (remote, locked, access-controlled state)
# PROVISIONAL: ADR-014 Proposed
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
#
# Partial backend configuration. The state storage account is NOT created by this code
# (documented bootstrap, manual prerequisite P-02 in docs/deployment/DEPLOY-PLAN.md).
# Supply the rest at init time, one state key per environment, for example:
#   terraform init \
#     -backend-config="resource_group_name=$STATE_RG" \
#     -backend-config="storage_account_name=$STATE_STORAGE_ACCOUNT" \
#     -backend-config="container_name=$STATE_CONTAINER" \
#     -backend-config="key=<environment>.tfstate"
# where the values come from the GitHub environment variables of the infra environment.

terraform {
  backend "azurerm" {
    use_oidc         = true
    use_azuread_auth = true
  }
}
