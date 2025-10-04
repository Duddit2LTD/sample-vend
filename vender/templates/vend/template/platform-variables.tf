# This environment, and azure configuration
variable "LOCATION" {
  type        = string
  description = "The location determined for this environment"
}

variable "BOOTSTRAPPED" {
  type        = string
  description = "Platform variable, used during vending process."
}

variable "ENVIRONMENT" {
  type        = string
  description = "Name of this environment, is used to create the naming, and automatically the state file"
}

variable "ENVIRONMENTS" {
  type        = string
  description = "CSV list of environments"
}

variable "SPLIT_ENVIRONMENTS" {
  type        = string
  description = "CSV further split list of environments"  
}

variable "SUBSCRIPTION_ID" {
  type        = string
  description = "The id of the target subscription"
}

variable "SUBSCRIPTION_NAME" {
  type        = string
  description = "The name of the target subscription"  
}

variable "STORAGE_ACCOUNT" {
  type        = string
  description = "The storage account used to store state for this environment"
}

variable "STORAGE_ACCOUNT_RESOURCE_GROUP" {
  type        = string
  description = "The resource group used for the storage account"
}


# Enterprise Landing Zone attributes for this platform and region

# Global DNS (Connectivity)
variable "GLOBAL_DNS_SUBSCRIPTION" {
  type        = string
  description = "The global DNS subscription ID where private dns zones are located for private endpoint creation"
  sensitive   = true
}

variable "GLOBAL_DNS_RESOURCE_GROUP" {
  type        = string
  description = "The global DNS resource group where private dns zones are located for private endpoint creation"
  sensitive   = true
}

# Log analytics (Management)
variable "LAW_SUBSCRIPTION_ID" {
  type        = string
  description = "The management subscription id (where the loganalytics workspace and management components are located)"
}

variable "LAW_RESOURCE_GROUP" {
  type        = string
  description = "The resource group in the management subscription used by the log analytics workspace"
}

variable "LAW_RESOURCE_ID" {
  type        = string
  description = "The resource id of the log analytics workspace"
}

variable "LAW_WORKSPACE_ID" {
  type        = string
  description = "The id of the log analytics workspace"
}

variable "LAW_WORKSPACE_NAME" {
  type        = string
  description = "The name of the log analytics workspace"
}


# Networking
variable "NETWORK_RESOURCE_GROUP" {
  type        = string
  description = "The resource group where the vnet and associated network components are"
}

variable "VNET_ID" {
  type        = string
  description = "The id of the vnet deployed"
}

variable "VNET_NAME" {
  type        = string
  description = "The name of the vnet deployed"
}

variable "NSG_ID" {
  type        = string
  description = "The resource id of the nsg to use primarily for network rules"
}

variable "NSG_NAME" {
  type        = string
  description = "The name of the nsg to use primarily for network rules"
}

variable "PLINK_SUBNET_NAME" {
  type        = string
  description = "The name of the subnet to place private links into"
}

variable "RT_ID" {
  type        = string
  description = "The id of the deployed route table"
}

variable "RT_NAME" {
  type        = string
  description = "The name of the deployed route table"
}

variable "FIREWALLIP" {
  type        = string
  description = "The IP of the firewall within the local hub - used for route tables"
}

variable "ASGS" {
  type        = string
  description = "Json map of asg's built by the vending deployment"
}

# Keys and Encryption
variable "CMK_KEYVAULT_RG" {
  type        = string
  description = "Name of the resource group used to house the Keyvault used for customer managed keys"
}

variable "CMK_KEYVAULT_NAME" {
  type        = string
  description = "Name of the Keyvault used for customer managed keys"
}

variable "CMK_DES_ID" {
  type        = string
  description = "Resource ID of the disk encryption set"
}

variable "CMK_STORAGE_KEY_NAME" {
  type        = string
  description = "Name of the autorotating key used for storage encryption"
}

# Security Groups
variable "APPOWNERS_GROUP_ID" {
  type        = string
  description = "Object ID of the AAD group app owners"
}

variable "NETOPS_GROUP_ID" {
  type        = string
  description = "Object ID of the AAD group network operators"
}

variable "SECOPS_GROUP_ID" {
  type        = string
  description = "Object ID of the AAD group security operations"
}

variable "SUBOWNERS_GROUP_ID" {
  type        = string
  description = "Object ID of the AAD group subscription owners"
}
