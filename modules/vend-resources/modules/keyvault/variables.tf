variable "location" {
  description = "Location to deploy the storage account into."
  type        = string
}
variable "resource_group_name" {
  description = "Resource group to deploy the storage account into."
  type        = string  
}
variable "sku" {
  description = "The keyvault sku, standard or premium"
  type = string
  default = "standard"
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
variable "rsv_enabled" {
  description = "Deploy the keys for a recovery services vault"
  type = bool
  default = false  
}
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "contact_name" {
  type    = string
  default = null
}
variable "contact_email" {
  type    = string
  default = null
}
variable "contact_phone" {
  type    = string
  default = null
}
variable "BOOTSTRAP" {
  type = bool
  default = false
}