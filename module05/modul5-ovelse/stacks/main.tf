# Stacken setter komponentene sammen.
# Ingen provider her – den arves fra miljømappa som kaller stacken.

module "network" {
  source = "../modules/network"
  name_prefix         = var.name_prefix
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "random_password" "demo" {
  length  = 24
  special = true
}
