module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

locals {
    workload_prefix                     = lower(join("-", compact([var.name_prefix ,module.region.location_short, var.workload_name, var.workload_environment])))  
}

module "naming" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(local.workload_prefix), "jmp"])
}
