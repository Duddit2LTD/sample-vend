variable "location" {
  description = "Location to deploy the virtual network spoke into."
  type = string
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type = string
}
variable "vnet_address_space" {
  description = "The address space to assign to the vnet"
  type = string
}
variable "private_link_subnet_size" {
  description = "The private link subnet size (e.g. /28)"
  type    = number
  default = 0
}
variable "private_link_subnet_override" {
  type    = string
  default = null
}
variable "vwan_hub_id" {
  type    = string
  default = null
}
variable "hub_vnet_id" {
  type    = string
  default = null
}
variable "hub_router_ip" {
  type = string
  default = null
}
variable "ddos_id" {
  type    = string
  default = null
}
variable "dnsservers" {
  type    = list(string)
  default = null
}
variable "adcservers" {
  type    = list(string)
  default = []
}
variable "bastion_resource_group_name" {
  type    = string
  default = ""
}
variable "bastion_vnet_name" {
  type    = string
  default = ""
}
variable "bastion_vnet_id" {
  type    = string
  default = ""
}
variable "pdns_zones" {
  type = object(
    {
      subscription_id = string
      resource_group_name = string
      zones = map(string)
    }    
  )
  default = null
}
variable "tags" {
  type = map(any)
  default = {
  }
}
variable "deploy_nsg_baseline" {
  type    = bool
  default = true
}
variable "baseline_ordinal" {
  type    = number
  default = 100
}
variable "custom_nsg_rules" {
  description = "Custom NSG Rules, iterating from 200 through to 4000"
  type = list(object(
    {
      name                                 = string
      priority                             = number
      access                               = string
      direction                            = string
      destinationAddressPrefix             = optional(string, null)
      destinationAddressPrefixes           = optional(list(string), [])
      destinationApplicationSecurityGroups = optional(list(string), [])
      destinationPortRange                 = string
      protocol                             = string
      sourceAddressPrefix                  = optional(string, null)
      sourceAddressPrefixes                = optional(list(string), [])
      sourceApplicationSecurityGroups      = optional(list(string), [])
      sourcePortRange                      = string
    }
  ))
  default = []
}
variable "network_watcher_enabled" {
  type = bool
  default = false
}
variable "flow_logs_storage_account_id" {
  type = string
  default = null
}
variable "flow_logs_retention" {
  type = number
  default = 30
}
variable "log_analytics_workspace_resource_id" {
  type = string 
  default = null
}
variable "log_analytics_workspace_id" {
  type = string 
  default = null
}
variable "log_analytics_workspace_region" {
  type = string 
  default = null
}
variable "traffic_analytics_window" {
  type = number
  default = 60
}
variable "propogate_routes" {
  type = bool
  default = false
}
variable "use_1918_routes" {
  type = bool
  default = false  
}
variable "create_watcher_rg" {
  type = bool
  default = true
}