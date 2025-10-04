variable "location" {
  type = string
  description = "Provide the desired location for this subnet"
}

variable "application" {
    type = string
    description = "Provide the name of the application being subnetted"
}

variable "cidr" {
  type = string
  description = "Provide the desired CIDR range or size for this application (single subnet)"
  default = null
}

# Used for multi-tier applications

variable "cidrs" {
  type = list(string)
  description = "Provide the desired CIDR ranges or sizes for this application (multiple subnet)"
  default = []
}

variable "tiers" {
  type = list(string)
  description = "Provide the names of any application tiers within this application (default: none)"
  default = []
}

# Testing configuration and security enablement

variable "test_mode" {
  type = bool
  description = "Place the application into test mode (protected traffic)"
  default = false
}

variable "nsg_ordinal" {
  type = number 
  description = "The ordinal to use for nsg rule indexing (default: autocalc)"
  default = null
}

variable "test_rules" {
  type = list(object(
    {
      name                                 = string
      access                               = string
      direction                            = string
      destinationAddressPrefix             = optional(string, null)
      destinationAddressPrefixes           = optional(list(string), null)
      destinationApplicationSecurityGroups = optional(list(string), null)
      destinationPortRange                 = string
      protocol                             = string
      sourceAddressPrefix                  = optional(string, null)
      sourceAddressPrefixes                = optional(list(string), null)
      sourceApplicationSecurityGroups      = optional(list(string), null)
      sourcePortRange                      = string
    }
  ))
  default = []  
  description = "Provide a list of nsg rules which facilitate application testing and access"
}

# Used to determine if running inside a build runner with MSI or not. 
variable "buildagent" {
  type = bool
  default = false
}
