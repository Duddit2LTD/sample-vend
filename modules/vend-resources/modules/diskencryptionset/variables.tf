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
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "keyvault_id" {
  description = "Keyvault vault ID"
  type = string  
}
variable "vault_uri" {
  description = "Keyvault vault URI"
  type = string
}