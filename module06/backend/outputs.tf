output "keyvault_name" {
  description = "Navnet på hvelvet."
  value       = azurerm_key_vault.demo.name
}

output "storage_account_name" {
  description = "Navnet på state-kontoen – brukes i az storage blob list (B8)."
  value       = azurerm_storage_account.state.name
}


output "backend_hcl" {
  description = "Innholdet i ../backend.hcl (partial backend configuration)."
  value       = <<-EOT
    resource_group_name  = "${azurerm_resource_group.backend.name}"
    storage_account_name = "${azurerm_storage_account.state.name}"
    container_name       = "${azurerm_storage_container.tfstate.name}"
    use_azuread_auth     = true
  EOT
}
