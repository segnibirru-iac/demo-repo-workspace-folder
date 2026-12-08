variable "name_prefix" {
  description = "Navneprefiks, f.eks. \"sb95-tisip-iac\"."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.name_prefix))
    error_message = "name_prefix kan bare inneholde små bokstaver, tall og bindestrek (3–20 tegn)."
  }
}

variable "location" {
  description = "Azure-region nettverket opprettes i."
  type        = string
}

variable "resource_group_name" {
  description = "Ressursgruppen nettverket skal ligge i."
  type        = string
}

variable "ssh_source_prefix" {
  description = "Hvor SSH (port 22) er tillatt fra. Aldri \"*\"."
  type        = string
  default     = "VirtualNetwork" # Azure-tag: bare trafikk fra eget VNet
}
