locals {
  core_data = data.terraform_remote_state.cicd.outputs.elz-data
}

module "region" {
  # checkov:skip=CKV_TF_1: No module hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

locals {
  submgs = {
    "corp"    = local.core_data.corp_management_group
    "online"  = local.core_data.online_management_group
    "sandbox" = local.core_data.sandbox_management_group
  }

  subshortcodes = {
    "Production"  = "p"
    "Staging"     = "s"
    "Testing"     = "t"
    "Development" = "d"
    "Sandbox"     = "sb"
  }

  subowner_role_id = coalesce(var.role_subowners_id, local.core_data.subowners_role_id)
  appowner_role_id = coalesce(var.role_appowner_id, local.core_data.appowners_role_id)
  netops_role_id   = coalesce(var.role_netops_id, local.core_data.networkmanagement_role_id)
  secops_role_id   = coalesce(var.role_secops_id, local.core_data.securityops_role_id)

  workload = coalesce(var.workload_name, var.ADO_REPO)
  
  subscription_name = lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}", module.region.location_short, var.subscription_workload, local.workload, var.workload_environment, "sub"])))
  vnet_name         = lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}", module.region.location_short, var.subscription_workload, local.workload, var.workload_environment, "net"])))

  paired_subscription_name = lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}", module.region.paired_location.location_short, var.subscription_workload, local.workload, var.workload_environment, "sub"])))
  paired_vnet_name         = lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}", module.region.paired_location.location_short, var.subscription_workload, local.workload, var.workload_environment, "net"])))

  subscription_type = var.subscription_type == "Production" || var.subscription_type == "Staging" ? "Production" : "DevTest"

}
