terraform {
  required_version = ">= 1.16.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.4"
    }
  }
}

# Subscription settes i terminalen
provider "azurerm" {
  features {}

  resource_providers_to_register = ["Microsoft.Storage", "Microsoft.KeyVault"]
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "backend" {
  name     = local.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "state" {
  name                            = local.storage_account_name
  resource_group_name             = azurerm_resource_group.backend.name
  location                        = azurerm_resource_group.backend.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = local.tags



  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }
  }
}


resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id # azurerm 5.x-formen
  container_access_type = "private"
}



resource "azurerm_key_vault" "demo" {
  name                       = local.key_vault_name
  location                   = azurerm_resource_group.backend.location
  resource_group_name        = azurerm_resource_group.backend.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  tags                       = local.tags
}



resource "azurerm_role_assignment" "meg_contributor" {
  scope                = azurerm_resource_group.backend.id
  role_definition_name = "Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "meg_blob" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "meg_kv" {
  scope                = azurerm_key_vault.demo.id
  role_definition_name = "Key Vault Secrets Officer" # kan forvalte hemmeligheter
  principal_id         = data.azurerm_client_config.current.object_id
}


resource "azurerm_role_assignment" "pipeline_contributor" {
  scope                = azurerm_resource_group.backend.id
  role_definition_name = "Contributor"
  principal_id         = var.pipeline_principal_id
}

resource "azurerm_role_assignment" "pipeline_blob" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.pipeline_principal_id
}

resource "azurerm_role_assignment" "pipeline_kv" {
  scope                = azurerm_key_vault.demo.id
  role_definition_name = "Key Vault Secrets User" # kan bare lese – minste privilegium
  principal_id         = var.pipeline_principal_id
}
