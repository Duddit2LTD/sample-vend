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
  description = "The subnet id to use for a private endpoint"
  type        = string
  default     = null
}
variable "keyvault_enabled" {
  description = "Defines if the CMK keyvault has been enabled"
  type = bool
  default = false
}
variable "keyvault_id" {
  description = "The keyvault id for the keyvault"
  type        = string
  default     = null
}
variable "keyvault_uri" {
  description = "The uri for the keyvault"
  type        = string
  default     = null
}
variable "storage_key_name" {
  description = "The key name for the customer managed key for storage"
  type        = string
  default     = null
}
variable "tags" {
  type = map(any)
  default = {
  }
}
