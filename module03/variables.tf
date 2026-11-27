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
  description = "Azure-region (programmatisk navn, Kun regioner tillatt i tenanten."
  type        = string
  default     = "norwayeast"

  validation {
    condition     = contains(["northeurope", "uksouth", "westeurope", "norwayeast", "norwaywest"], var.location)
    error_message = "Ugyldig location. Tillatte verdier i tenanten: northeurope, uksouth, westeurope, norwayeast, norwaywest."
  }
}

variable "ssh_public_key" {
  description = "Offentlig SSH-nøkkel for admin-brukeren på VM-en"
  type        = string
}

variable "nsg_rules" {
  description = "Innkommende regler NSG-en skal generere"
  type = list(object({
    name     = string
    priority = number
    port     = string
  }))
  default = [
    { name = "allow_ssh", priority = 100, port = "22" },
  ]
}