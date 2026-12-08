
terraform {
  required_version = ">= 1.16.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.4"
    }
  }


  backend "azurerm" {}
}

# Subscription settes i terminalen
provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location
}

module "network" {
  source = "git::https://github.com/segnibirru-iac/demo-repo-workspace-folder.git//modules/network?ref=network-v1.1.0"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}
