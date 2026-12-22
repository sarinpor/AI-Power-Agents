# Source: ARCHITECTURE section 9 ("database is reached through private access (VNet integration) ... not exposed to the internet"),
#         COST-ESTIMATE S-08 (one private DNS zone per environment), AQ-004 (network exposure, assumed)
# PROVISIONAL: ADR-001 Proposed — blocked by AQ-001
# PROVISIONAL: ADR-004 Proposed
# PROVISIONAL: ADR-014 Proposed
# Traces to threat: T-021 (data exposed in transit/at rest), TB-3 (app to database stays inside the subscription).
# Not created (no driver): network security groups, firewall, private endpoints for the web app (revisit with AQ-004 / AQ-001).

variable "name" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "tags" { type = map(string) }
variable "vnet_cidr" { type = string }
variable "app_subnet_cidr" { type = string }
variable "db_subnet_cidr" { type = string }

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

# Regional VNet integration for the web app.
resource "azurerm_subnet" "app" {
  name                 = "snet-app"
  resource_group_name  = var.resource_group
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.app_subnet_cidr]

  delegation {
    name = "web-app"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

# Delegated subnet for PostgreSQL Flexible Server (private access).
resource "azurerm_subnet" "db" {
  name                 = "snet-db"
  resource_group_name  = var.resource_group
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [var.db_subnet_cidr]

  delegation {
    name = "postgres"
    service_delegation {
      name    = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

# The zone name must end with .postgres.database.azure.com (to be confirmed against provider documentation).
resource "azurerm_private_dns_zone" "db" {
  name                = "${var.name}.private.postgres.database.azure.com"
  resource_group_name = var.resource_group
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "db" {
  name                  = "link-${var.name}"
  resource_group_name   = var.resource_group
  private_dns_zone_name = azurerm_private_dns_zone.db.name
  virtual_network_id    = azurerm_virtual_network.this.id
  tags                  = var.tags
}

output "app_subnet_id" { value = azurerm_subnet.app.id }
output "db_subnet_id" { value = azurerm_subnet.db.id }
output "private_dns_zone_id" { value = azurerm_private_dns_zone.db.id }
