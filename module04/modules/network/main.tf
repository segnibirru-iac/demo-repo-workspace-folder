# Child-modul: nettverk
#
# Flyttet fra module03/main.tf. Modulen ser ingenting i root-modulen –
# verken ressursgruppen, var.kortnavn eller local.name_prefix. Alt den
# trenger kommer inn som variabler (variables.tf):
#
#   module03 (root)                        ->  module04 (child)
#   local.name_prefix                      ->  var.name_prefix
#   azurerm_resource_group.main.location   ->  var.location
#   azurerm_resource_group.main.name       ->  var.resource_group_name
#
# Ingen provider-blokk her: modulen arver provideren fra root.

resource "azurerm_virtual_network" "this" {
  name                = "${var.name_prefix}-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = var.resource_group_name
}

# VNet ligger i samme modul, så azurerm_virtual_network.this.name virker fortsatt.
resource "azurerm_subnet" "this" {
  name                 = "${var.name_prefix}-snet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = ["10.0.1.0/24"]
}
