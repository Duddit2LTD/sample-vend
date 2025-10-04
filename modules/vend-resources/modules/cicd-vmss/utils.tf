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

data "azurerm_location" "location" {
  location = module.region.location
}
