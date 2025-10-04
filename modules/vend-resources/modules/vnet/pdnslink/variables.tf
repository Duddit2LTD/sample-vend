variable "resource_group_name" {
  type = string
  description = "The resource group name where the private dns zone is located"
}

variable "private_dns_zone_name" {
  type = string
  description = "The name of the private dns zone to link"
}

variable "virtual_network_name" {
  type = string
  description = "The virtual network name of the vnet being linked"
}

variable "virtual_network_id" {
  type = string
  description = "The virtual network id of the vnet being linked"
}
