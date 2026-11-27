# Kontrakten – inn: det modulen trenger fra den som kaller den.
# Ingen defaults: kalleren må bevisst sende inn alle tre.

variable "name_prefix" {
  description = "Navneprefiks for ressursene, f.eks. \"<kortnavn>-tisip-iac\". Sendes inn fra root (local.name_prefix)."
  type        = string
}

variable "location" {
  description = "Azure-region nettverket opprettes i."
  type        = string
}

variable "resource_group_name" {
  description = "Navnet på ressursgruppen nettverket skal ligge i."
  type        = string
}
