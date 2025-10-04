module "region" {
  # checkov:skip=CKV_TF_1: No module hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

locals {
  tags = merge(var.tags,
    {
      applicationname = var.workload_name
      environment     = var.workload_environment
    }
  )

  submgs = {
    "corp"    = var.elz.corp_management_group
    "online"  = var.elz.online_management_group
    "sandbox" = var.elz.sandbox_management_group
  }

  subshortcodes = {
    "Production"  = "p"
    "Staging"     = "s"
    "Testing"     = "t"
    "Development" = "d"
    "Sandbox"     = "sb"
  }

  subowner_role_id = coalesce(var.role_subowners_id, var.elz.subowners_role_id)
  appowner_role_id = coalesce(var.role_appowner_id, var.elz.appowners_role_id)
  netops_role_id   = coalesce(var.role_netops_id, var.elz.networkmanagement_role_id)
  secops_role_id   = coalesce(var.role_secops_id, var.elz.securityops_role_id)

  automation_regions             = keys(var.elz.management.automation)
  automation_region              = contains(local.automation_regions, module.region.location_cli) ? module.region.location_cli : contains(local.automation_regions, module.region.paired_location.location_cli) ? module.region.paired_location.location_cli : null
  automation_subscription_id     = try(var.elz.management.automation[local.automation_region].subscription_id, null)
  automation_account_name        = try(var.elz.management.automation[local.automation_region].account_name, null)
  automation_resource_group_name = try(var.elz.management.automation[local.automation_region].resource_group_name, null)
  automation_resource_id         = try(var.elz.management.automation[local.automation_region].resource_id, null)

  logging_regions                     = keys(var.elz.management.logging)
  log_analytics_workspace_region      = try(var.elz.management.logging[module.region.location_cli].workspace_region, contains(local.logging_regions, module.region.location_cli) ? module.region.location_cli : contains(local.logging_regions, module.region.paired_location.location_cli) ? module.region.paired_location.location_cli : null)
  log_analytics_subscription_id       = try(var.elz.management.logging[local.log_analytics_workspace_region].subscription_id, null)
  log_analytics_resource_group_name   = try(var.elz.management.logging[local.log_analytics_workspace_region].resource_group_name, null)
  log_analytics_workspace_resource_id = try(var.elz.management.logging[local.log_analytics_workspace_region].resource_id, null)
  log_analytics_workspace_id          = try(var.elz.management.logging[local.log_analytics_workspace_region].workspace_id, null)
  log_analytics_workspace_name        = try(var.elz.management.logging[local.log_analytics_workspace_region].workspace_name, null)


  workload_short_prefix = lower(join("-", compact([module.region.location_short, var.workload_name, var.workload_environment])))
  workload_prefix       = lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}", module.region.location_short, var.workload_name, var.workload_environment])))
  subscription_name     = lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}", module.region.location_short, var.subscription_workload, var.workload_name, var.workload_environment, "sub"])))
  subscription_type     = var.subscription_type == "Production" || var.subscription_type == "Staging" ? "Production" : "DevTest"


  # role_assignments_map is a map of role assignments that will be created.
  # We need this as a for_each loop must have unique keys, these are generated using
  # the uuidv5 function to ensure predictable output.

  # We're using jsonencode to hide any sensitives from the weird behaviour in TF, the result is a guid, which can't be sensitive, but
  #  the overzealous tf detection code and catch 22 beheaviour with nonsensitive causes us havoc. 

  role_assignments_map = {
    for ra in var.role_assignments :
    uuidv5("url", nonsensitive(jsonencode("${ra.principal_id}${ra.definition}${module.subscription.subscription_resource_id}${ra.relative_scope}"))) => {
      principal_id = ra.principal_id,
      definition   = ra.definition,
      scope        = startswith(ra.relative_scope, "/subscriptions/") ? ra.relative_scope : "${module.subscription.subscription_resource_id}${ra.relative_scope}",
    }
    if var.BOOTSTRAP == false && var.role_assignment_enabled && can(regex("^[a-f\\d]{4}(?:[a-f\\d]{4}-){4}[a-f\\d]{12}$", ra.principal_id))
  }

  ## Where the user has supplied serviceprinciple for RBAC 
  role_assignments_map_sp = {
    for ra in var.role_assignments :
    uuidv5("url", nonsensitive(jsonencode("${ra.principal_id}${ra.definition}${module.subscription.subscription_resource_id}${ra.relative_scope}"))) => {
      principal_id = null #module.service_principle[0].principle_id,
      definition   = ra.definition,
      scope        = startswith(ra.relative_scope, "/subscriptions/") ? ra.relative_scope : "${module.subscription.subscription_resource_id}${ra.relative_scope}",
    }
    if var.BOOTSTRAP == false && var.role_assignment_enabled && (ra.principal_id == "serviceprinciple" || ra.principal_id == "serviceprincipal") && try(module.serviceprincipal[0].principle_id, "") != ""
  }

  ## Where the user has supplied a managed identity for RBAC
  role_assignments_map_mi = {
    for ra in var.role_assignments :
    uuidv5("url", nonsensitive(jsonencode("${ra.principal_id}${ra.definition}${module.subscription.subscription_resource_id}${ra.relative_scope}"))) => {
      principal_id = module.managedidentities[ra.principal_id].principal,
      definition   = ra.definition,
      scope        = startswith(ra.relative_scope, "/subscriptions/") ? ra.relative_scope : "${module.subscription.subscription_resource_id}${ra.relative_scope}",
    }
    if var.BOOTSTRAP == false && var.role_assignment_enabled && can(regex("^[a-f\\d]{4}(?:[a-f\\d]{4}-){4}[a-f\\d]{12}$", ra.principal_id)) == false && ra.principal_id != "serviceprinciple" && ra.principal_id != "serviceprincipal"
  }

}
