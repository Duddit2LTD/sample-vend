variable "recovery_vault_name" {
  description = "The name prefix for this workload"
  type        = string
}
variable "resource_group_name" {
  description = "The resource group for this recovery services vault"
  type        = string
}
variable "primary_fabric_name" {
  description = "The name of the primary fabric"
  type        = string
}
variable "secondary_fabric_name" {
  description = "The name of the secondary fabric"
  type        = string
}
variable "primary_container_name" {
  description = "The name of the primary container"
  type        = string
}
variable "secondary_container_id" {
  description = "The id of the secondary container"
  type        = string
}
variable "replication_policy_id" {
  description = "The id of the replication policy"
  type        = string
}
variable "primary_network_id" {
  description = "The id of the primary network"
  type        = string  
}
variable "secondary_network_id" {
  description = "The id of the secondary network"
  type        = string
}