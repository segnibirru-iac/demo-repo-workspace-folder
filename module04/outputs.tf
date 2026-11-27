output "resource_group_name" {
  description = "Navnet på ressursgruppen – brukes til å sjekke at den er borte etter destroy"
  value       = azurerm_resource_group.main.name
}

output "subnet_id" {
  description = "ID til subnettet, hentet fra nettverksmodulen"
  value       = module.network.subnet_id
}

output "name_prefix" {
  description = "Prefikset alle ressursnavn er bygget fra"
  value       = local.name_prefix
}

