# Root-modul for øving 4
#
# Root beholder terraform-blokken, provideren og ressursgruppen, og kaller
# nettverksmodulen. VNet og subnett er flyttet til ./modules/network.
# Public IP, NIC, VM og NSG fra øving 3 er fjernet – øving 4 har ingen VM.

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# subscription_id er ikke hardkodet lenger. Sett den i terminalen før init/plan:
#   PowerShell: $env:ARM_SUBSCRIPTION_ID = "<din-subscription-id>"
provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = local.resource_group_name
  location = var.location

  tags = {
    student = var.kortnavn
    course  = "iac"
  }
}

# Kall-stedet for child-modulen. Argumentnavnene må matche
# variablene i modules/network/variables.tf – kontrakten er streng.
#
# name_prefix = local.name_prefix (ikke var.project) – ellers forsvinner
# kortnavnet fra ressursnavnene og de kolliderer med medstudentenes.
#
# Referansene til azurerm_resource_group.main gir en implisitt avhengighet:
# ressursgruppen opprettes før nettverket, uten depends_on.
module "network" {
  source = "./modules/network"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}
