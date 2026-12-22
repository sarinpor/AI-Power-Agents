# Source: ADR-014 (IaC tool), ADR-001 (Azure, Southeast Asia), ADR-012 (environments)
# PROVISIONAL: ADR-014 Proposed
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
#
# NOT VALIDATED: written without provider documentation and without Terraform installed
# (see docs/deployment/DEPLOY-PLAN.md section 12).

terraform {
  # PIN BEFORE FIRST RUN (plan section 11): add  required_version = "= <exact Terraform CLI version>"

  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      # PIN BEFORE FIRST RUN (plan section 11): add  version = "= <exact azurerm provider version>"
      # and commit the generated .terraform.lock.hcl.
    }
  }
}

# Authentication: the pipeline signs in with a short-lived federated credential (azure/login, OIDC)
# and exports ARM_USE_OIDC / ARM_CLIENT_ID / ARM_TENANT_ID / ARM_SUBSCRIPTION_ID for the run.
# No credential, tenant or subscription value is stored in this folder.
provider "azurerm" {
  features {}
}
