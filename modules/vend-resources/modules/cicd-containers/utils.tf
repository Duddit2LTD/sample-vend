module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

module "naming_cicd" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix), "cicd"])
}

# Get the configuration of the AzureAD provider
data "azuread_client_config" "current" {}

data "azurerm_location" "location" {
  location = module.region.location
}

data "azurerm_location" "location_pair" {
  location = module.region.paired_location.location
}
