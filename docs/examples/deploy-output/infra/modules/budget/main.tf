# Source: COST-ESTIMATE section 3 (monthly totals; Expected: prod 150.90, test 36.84, dev 36.84 USD), checklist A (budget alert exists)
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001   (the estimate rests on Azure Southeast Asia pay-as-you-go prices)
# PROVISIONAL: ADR-014 Proposed
#
# The estimate excludes 4 lines marked TBV (outbound data transfer, three private DNS zones) and the items in COST-ESTIMATE
# section 5, so real cost can exceed the budget without being an error. Thresholds: 80 % actual, 100 % actual, 100 % forecast.

variable "name" { type = string }
variable "resource_group_id" { type = string }
variable "amount" { type = number }
variable "start_date" { type = string }
variable "contact_emails" { type = list(string) }

resource "azurerm_consumption_budget_resource_group" "this" {
  name              = "budget-${var.name}"
  resource_group_id = var.resource_group_id
  amount            = var.amount
  time_grain        = "Monthly"

  time_period {
    start_date = var.start_date
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.contact_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.contact_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = var.contact_emails
  }
}
