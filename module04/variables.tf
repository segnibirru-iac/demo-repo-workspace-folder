variable "kortnavn" {
  description = "Ditt unike kortnavn. Brukes som prefiks i alle ressursnavn."
  type        = string

  # Ingen default – denne MÅ settes bevisst (terraform.tfvars, -var eller interaktivt)

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.kortnavn))
    error_message = "kortnavn må være 3-8 tegn og kun inneholde små bokstaver og tall."
  }
}

variable "project" {
  description = "Kort prosjektnavn brukt i ressursnavn"
  type        = string
  default     = "iac"

  validation {
    condition     = length(var.project) <= 10
    error_message = "Prosjektnavnet kan ikke være lengre enn 10 tegn."
  }
}

variable "location" {
  description = "Azure-region (programmatisk navn). Kun regioner tillatt i tenanten."
  type        = string
  default     = "norwayeast"

  # norwaywest er fjernet – tenanten tillater bare disse fire (Azure Policy)
  validation {
    condition     = contains(["norwayeast", "westeurope", "northeurope", "uksouth"], var.location)
    error_message = "Ugyldig location. Tillatte verdier i tenanten: norwayeast, westeurope, northeurope, uksouth."
  }
}

# ssh_public_key og nsg_rules fra øving 3 er fjernet – ingen VM eller NSG i øving 4.
