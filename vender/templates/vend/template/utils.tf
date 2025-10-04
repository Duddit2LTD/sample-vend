module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.LOCATION
}

data "azuread_client_config" "current" {}

data "azurerm_location" "region" {
  location = module.region.location
}

data "azurerm_location" "paired_region" {
  location = module.region.paired_location.location
}

# Get the deployed virtual network
data "azurerm_virtual_network" "vnet" {
  name = var.VNET_NAME
  resource_group_name = var.NETWORK_RESOURCE_GROUP
}

# Get the existing private link subnet
data "azurerm_subnet" "plink_subnet" {
  name                 = var.PLINK_SUBNET_NAME
  virtual_network_name = var.VNET_NAME
  resource_group_name  = var.NETWORK_RESOURCE_GROUP
}

data "azurerm_subnet" "subnets" {
  for_each             = toset(data.azurerm_virtual_network.vnet.subnets)
  name                 = each.key
  virtual_network_name = var.VNET_NAME
  resource_group_name  = var.NETWORK_RESOURCE_GROUP
}
