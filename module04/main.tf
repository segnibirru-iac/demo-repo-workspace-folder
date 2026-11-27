terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Subscription settes i terminalen: $env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
}

# Argumentene må matche variablene i modules/network/variables.tf.
# local.name_prefix (ikke var.project) sørger for at kortnavnet står i alle navn.
module "network" {
  source = "./modules/network"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}

