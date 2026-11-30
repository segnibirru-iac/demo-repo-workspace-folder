variable "name_prefix" {
  description = "Navneprefiks fra miljøet, f.eks. \"sb95-iac-dev\"."
  type        = string
}

variable "location" {
  description = "Azure-region."
  type        = string
}

variable "resource_group_name" {
  description = "Ressursgruppen som miljøet har opprettet."
  type        = string
}

