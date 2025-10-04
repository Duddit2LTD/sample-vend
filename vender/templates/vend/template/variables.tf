# Variables used by the deployment, and taken from tfvars inputs to drive persona of the environments

variable "company_prefix" {
  type        = string
  description = "The company prefix to use when naming components"
  default     = "fbd"
}

variable "environment_prefix" {
  type        = string
  description = "A single char to reflect the environment naming"
  default     = "landingzone"
}

variable "product" {
  type        = string
  description = "This product / application used in naming conventions"
  default     = "generic"
}

variable "default_tags" {
  type = map(string)
  default = {
      applicationowner       = "TBC"
      applicationname        = "TBC"
      applicationsupportteam = "TBC"
      backup                 = "Rubrik"
      change-request-ref     = "TBC"
      costcentre             = "IT"
      iac-or-portal          = "iac"
      creationdate           = "TBC"
      createdby              = "TBC"
      disasterrecovery       = "TBC"
      environment            = "TBC"
      matternumber           = "N/A"
      notes                  = "Notes" 
  }
}
