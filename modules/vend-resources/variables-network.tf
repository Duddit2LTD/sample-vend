# Network Variables 

variable "virtual_network_enabled" {
  type        = bool
  description = "Determines if the LZ has a virtual network deployed"
  default     = true
}
variable "hub_peering_enabled" {
  type        = bool
  description = "Determines if the LZ virtual network is peered with the respective regional hub"
  default     = true
}
variable "network_watcher_enabled" {
  type        = bool
  description = "Determines if network watcher should be deployed within the subscription"
  default     = true
}
variable "virtual_network_address_space" {
  type        = string
  description = "Provide the address space for the primary virtual network (overriding integrated IPAM)"
}
variable "private_link_subnet_size" {
  type = number
  description = "Provide the subnet size (CIDR format) for the private link subnet, or 0 to disable"
  default = 28
}
variable "private_link_subnet_override" {
  type = string
  description = "Override the private link subnet with a specific full cidr network range"
  default = null
}
variable "link_pdns" {
  type = bool
  default = false
  description = "Should this subnet link private dns zones, if not any components will need external dns resolution to be functional"
}
variable "dnsservers" {
  type = list(string)
  default = null
}
variable "deploy_nsg_baseline" {
  type = bool
  description = "Deploy the NSG baseline configuration for the virtual network"
  default = true
}
variable "nsg_baseline_start_ordinal" {
  type = number
  description = "Starting ordinal for nsg baseline"
  default = 100
}
variable "custom_nsg_rules" {
  description = "Custom NSG Rules, and any asgs with priorities from nsg_baseline_start_ordinal+100 through to 4000"
  type = list(object(
    {
      name                                = string
      priority                            = number
      access                              = string
      direction                           = string
      destinationAddressPrefix            = optional(string,null)
      destinationAddressPrefixes          = optional(list(string),[])
      destinationApplicationSecurityGroup = optional(string,"")
      destinationPortRange                = string
      protocol                            = string
      sourceAddressPrefix                 = optional(string,null)
      sourceAddressPrefixes               = optional(list(string),[])
      sourceApplicationSecurityGroup      = optional(string,"")
      sourcePortRange                     = string
    }
  ))
  default = []
}
variable "use_1918_routes" {
  description = "Create the default route table using RFC1918 routes to support CICD function"
  type = bool
  default = false
}