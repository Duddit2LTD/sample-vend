variable "location" {
  description = "Location to deploy the managed identity into."
  type        = string
}
variable "resource_group_name" {
  description = "Resource group to deploy the managed identity into."
  type        = string  
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type        = string
}
variable "name" {
  description = "The name for this managed identity"
  type        = string
}
variable "pdns_contributor_group" {
  description = "The object id for the PDNS contributor LZ group"
  type = string
  default = ""
}