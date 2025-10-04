variable "location" {
  description = "Location to deploy the container agents into."
  type        = string
}
variable "resource_group_name" {
  description = "Resource group to deploy the container agents into."
  type        = string  
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type        = string
}
variable "subnet_id" {
  description = "The subnet id to use for the container networking"
  type        = string
}
variable "private_dns_zones" {
  description = "The private dns zones list"
  type        = map(string)
}
variable "asg_ids" {
  description = "The application security group ids to use"
  type        = list(string)
  default     = null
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
  description = "The name of the storage key in the keyvault"
  type = string
}
variable "des_id" {
  description = "The id of the disk encryption set"
  type        = string
  default     = null
  validation {
    condition = var.des_id != null
    error_message = "CICD agent deployment requires the keyvault and des components to be enabled"
  }  
}
variable "adminuser" {
  type = string
  default = "cicdadminusr"  
}
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "setup_command" {
  type = string
  default = null
}
variable "paired_storage_account" {
  description = "Internal variable used to create region paired subscriptions."
  type = bool
  default = false
}
variable "storage_account_id" {
  description = "Storage Account id if supplied to upload data into."
  type = string
  default = null
}
variable "storage_account_name" {
  description = "Storage Account name if supplied to upload data into."
  type = string
  default = null
}
variable "storage_primary_connection_string" {
  description = "Storage Account name connection string if supplied to upload data into."
  type = string
  default = null
}
