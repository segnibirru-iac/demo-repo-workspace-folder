# Kontrakten – ut: det eneste root-modulen kan lese fra modulen.
# En ressurs inne i modulen er usynlig utenfra til den eksporteres her.

output "subnet_id" {
  description = "ID til subnettet, til bruk for f.eks. en NIC."
  value       = azurerm_subnet.this.id
}
