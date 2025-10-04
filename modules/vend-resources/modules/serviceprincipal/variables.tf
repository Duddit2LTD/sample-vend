variable "location" {
  description = "Location to deploy the storage account into."
  type        = string
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type        = string
}
variable "keyvault_enabled" {
  description = "Defines if the CMK keyvault has been enabled"
  type        = bool
  default     = false
}
variable "keyvault_id" {
  description = "The keyvault id for the keyvault"
  type        = string
  default     = null
}
variable "storage_enabled" {
  type = bool
  default = false
}
variable "storage_account_id" {
  description = "The storage account id for any rbac"
  type    = string
  default = null
}
variable "enable_rbac" {
  type    = bool
  default = true
}
variable "enable_appdev" {
  type    = bool
  default = true
}
variable "devops_rbac_role_id" {
  type = string
}
variable "private_dns_group_id" {
  type = string
}
variable "owners" {
  type = list(string)
  default = null
}
variable "BOOTSTRAP" {
  description = "Set this to true the platform is being bootstrapped, this will enable public access to the storage to facilitate the state being migrated."
  type = bool
  default = false
}