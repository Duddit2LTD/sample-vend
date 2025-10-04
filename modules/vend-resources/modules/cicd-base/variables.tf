variable "location" {
  description = "Location to deploy the storage account into."
  type        = string
}
variable "resource_group_name" {
  description = "Resource group to deploy the storage account into."
  type        = string  
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type        = string
}
variable "subnet_id" {
  description = "The subnet id to use for the storage pep"
  type        = string
}
variable "private_dns_zones" {
  description = "The private dns zones list"
  type        = map(string)
}
variable "monitor_group_ids" {
  description = "The monitor group ids for this region pair"
  type = list(string)
}
variable "keyvault_enabled" {
  description = "Defines if the CMK keyvault has been enabled"
  type        = bool
  default     = false
  validation {
    condition = var.keyvault_enabled == true
    error_message = "CICD agent deployment requires the keyvault and des components to be enabled"
  }
}
variable "keyvault_id" {
  description = "The keyvault id for the keyvault"
  type        = string
}
variable "keyvault_uri" {
  description = "The uri for the keyvault"
  type        = string
}
variable "storage_key_name" {
  description = "The key name for the customer managed key for storage"
  type        = string
}
variable "enable_rbac" {
  type = bool
  default = true
}
variable "enable_appdev" {
  type = bool
  default = true  
}
variable "enable_appdev_reader" {
  type = bool
  default = false  
}
variable "devops_rbac_role_id" {
  type = string 
}
variable "private_dns_group_id" {
  type = string
}
variable "enable_acr_access" {
  type = bool
  default = false
}
variable "blob_containers" {
  type = list(string)
  default = []
}
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "BOOTSTRAP" {
  description = "Set this to true the platform is being bootstrapped, this will enable public access to the storage to facilitate the state being migrated."
  type = bool
  default = false
}
variable "BOOTSTRAPPED" {
  description = "Internal variable, used to indicate the platform was bootstrapped."
  type = number
  default = 3
}
variable "paired_storage_account" {
  description = "Internal variable used to create region paired subscriptions."
  type = bool
  default = false
}
variable "paired_storage_account_id" {
  description = "Internal variable used to create region paired subscriptions."
  type = string 
  default = null
}
variable "paired_storage_account_name" {
  description = "Internal variable used to create region paired subscriptions."
  type = string 
  default = null
}