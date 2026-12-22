# Source: ADR-010 (Application Insights workspace-based + Log Analytics + Azure Monitor alerts), ARCHITECTURE section 10 (logging & monitoring),
#         DR-07 / BRL-004 / T-023 (job did not run), T-024 (Entra sign-in failures), T-025 (connection exhaustion), NFR-PERF-001 (request timings)
# PROVISIONAL: ADR-010 Proposed
# PROVISIONAL: ADR-007 Proposed — blocked by Q-002   (job heartbeat window follows the release interval)
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-014 Proposed
#
# DEVIATION (AQ-017): ADR-010 and ARCHITECTURE section 9 describe ONE workspace shared by all environments.
# This module creates one workspace PER environment (stricter reading, T-019: prod logs not readable by the dev team).
# Cost impact vs COST-ESTIMATE S-05 not assessed.
#
# APPLICATION CONTRACT (AQ-018): the alerts below query log events that the application must emit. The event names are
# PROPOSED by this plan and are not implemented in the repository. Logs must not contain personal data (T-019).

variable "name" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "tags" { type = map(string) }
variable "log_retention" { type = number }
variable "alert_receivers" {
  type = list(object({
    name  = string
    email = string
  }))
}
variable "alert_thresholds" {
  type = object({
    failed_requests_count_per_5min  = number
    signin_failures_count_per_15min = number
    db_failed_connections_per_5min  = number
  })
}
variable "job_heartbeats" {
  type = map(object({
    event  = string
    window = string
  }))
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "log-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention
  tags                = var.tags
}

resource "azurerm_application_insights" "this" {
  name                = "appi-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"
  tags                = var.tags
}

# Recipients are parameters (AQ-010). With no receivers the group would be silent: the apply workflow refuses placeholders.
resource "azurerm_monitor_action_group" "ops" {
  name                = "ag-${var.name}"
  resource_group_name = var.resource_group
  short_name          = "ops"
  tags                = var.tags

  dynamic "email_receiver" {
    for_each = var.alert_receivers
    content {
      name                    = email_receiver.value.name
      email_address           = email_receiver.value.email
      use_common_alert_schema = true
    }
  }
}

# Alert 1: scheduled job did not complete within its window (BRL-004, T-023, ADR-007). One rule per job.
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "job_missed" {
  for_each             = var.job_heartbeats
  name                 = "alert-${var.name}-job-${each.key}-missed"
  location             = var.location
  resource_group_name  = var.resource_group
  scopes               = [azurerm_application_insights.this.id]
  severity             = 2
  evaluation_frequency = "PT5M"
  window_duration      = each.value.window
  description          = "Job ${each.key} did not report completion (event ${each.value.event}). BRL-004 / T-023."
  tags                 = var.tags

  criteria {
    query                   = "traces | where message has '${each.value.event}'"
    time_aggregation_method = "Count"
    operator                = "LessThan"
    threshold               = 1
    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.ops.id]
  }
}

# Alert 2: error-rate rise (ADR-010). Threshold is a proposed starting value.
resource "azurerm_monitor_metric_alert" "failed_requests" {
  name                = "alert-${var.name}-failed-requests"
  resource_group_name = var.resource_group
  scopes              = [azurerm_application_insights.this.id]
  description         = "Failed requests above threshold (ADR-010 error-rate alert)."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = var.tags

  criteria {
    metric_namespace = "microsoft.insights/components"
    metric_name      = "requests/failed"
    aggregation      = "Count"
    operator         = "GreaterThan"
    threshold        = var.alert_thresholds.failed_requests_count_per_5min
  }

  action {
    action_group_id = azurerm_monitor_action_group.ops.id
  }
}

# Alert 3: Entra sign-in failures (ADR-010, T-024, INT-001).
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "signin_failures" {
  name                 = "alert-${var.name}-signin-failures"
  location             = var.location
  resource_group_name  = var.resource_group
  scopes               = [azurerm_application_insights.this.id]
  severity             = 2
  evaluation_frequency = "PT5M"
  window_duration      = "PT15M"
  description          = "Entra sign-in failures above threshold (INT-001, T-024). Requires application event auth.signin.failed (AQ-018)."
  tags                 = var.tags

  criteria {
    query                   = "traces | where message has 'auth.signin.failed'"
    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = var.alert_thresholds.signin_failures_count_per_15min
    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [azurerm_monitor_action_group.ops.id]
  }
}

output "workspace_id" { value = azurerm_log_analytics_workspace.this.id }
output "action_group_id" { value = azurerm_monitor_action_group.ops.id }
output "app_insights_connection_string" {
  value     = azurerm_application_insights.this.connection_string
  sensitive = true
}
