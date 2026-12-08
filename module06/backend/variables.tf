variable "kortnavn" {
  description = "Ditt unike kortnavn fra modul 2 (små bokstaver og tall, 3-8 tegn). Ikke studentnummeret."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.kortnavn))
    error_message = "kortnavn må være 3-8 tegn og kun inneholde små bokstaver og tall."
  }
}

variable "location" {
  description = "Azure-region. Bruk samme region her og i nettverksprosjektet."
  type        = string
  default     = "norwayeast"

  validation {
    condition     = contains(["norwayeast", "westeurope", "northeurope", "uksouth"], var.location)
    error_message = "Ugyldig location. Tillatte verdier i tenanten: norwayeast, westeurope, northeurope, uksouth."
  }
}

variable "pipeline_principal_id" {
  description = "OBJECT-ID til service principal-en (az ad sp show --id <client-id> --query id -o tsv). IKKE client-ID, og IKKE Object ID fra appens Overview-side."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.pipeline_principal_id))
    error_message = "pipeline_principal_id må være en GUID (object-ID-en til service principal-en)."
  }
}

locals {
  # Storage account-navn tåler ikke bindestreker (3-24 tegn, globalt unikt).
  # Er navnet tatt av noen andre i Azure: legg på f.eks. "01" her og generer backend.hcl på nytt.
  storage_account_name = "stdemo${var.kortnavn}"
  resource_group_name  = "rg-demo-backend-${var.kortnavn}"
  key_vault_name       = "kv-demo-${var.kortnavn}"

  # keep = "true" er ikke pynt: oppryddingen i den delte subscriptionen
  # kan slette ressurser uten denne taggen.
  tags = {
    student = var.kortnavn
    course  = "iac"
    keep    = "true"
  }
}
