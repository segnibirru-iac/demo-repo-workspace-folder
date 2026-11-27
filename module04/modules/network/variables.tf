variable "name_prefix" {
  description = "Navneprefiks, f.eks. \"sb95-tisip-iac\"."
  type        = string
}

variable "location" {
  description = "Azure-region nettverket opprettes i."
  type        = string
}

variable "resource_group_name" {
  description = "Ressursgruppen nettverket skal ligge i."
  type        = string
}
