# Baseline PIM entitlements for each core enterprise scale rbac group (subscription scope)

resource "time_sleep" "wait_for_pim" {
  create_duration = "5m"
}

module "tf_pim_assignment_eligable_owners_reader" {
  depends_on      = [module.subscription, time_sleep.wait_for_pim]
  count           = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false ? 1 : 0
  source          = "./modules/pim"
  scope_id        = module.subscription.subscription_resource_id
  principal_id    = azuread_group.tf_group_owners[0].object_id
  role_definition = "Reader"
  request_type    = "AdminAssign"
  assignment_days = 90
  assignment_type = "permanent"
}

module "tf_pim_assignment_eligable_owners" {
  depends_on             = [module.subscription, time_sleep.wait_for_pim]
  count                  = var.BOOTSTRAP == false && var.role_assignment_enabled && var.BOOTSTRAP == false && var.paired_is_same_id == false  ? 1 : 0
  source                 = "./modules/pim"
  scope_id               = module.subscription.subscription_resource_id
  principal_id           = azuread_group.tf_group_owners[0].object_id
  role_definition_id     = local.subowner_role_id
  request_type           = "AdminAssign"
  assignment_days        = 365
  assignment_type        = "eligable"
  mfa_required           = true
  justification_required = true
  ticket_required        = false
}


module "tf_pim_assignment_eligable_netops" {
  depends_on             = [module.subscription, time_sleep.wait_for_pim]
  count                  = var.BOOTSTRAP == false && var.role_assignment_enabled && var.BOOTSTRAP == false && var.paired_is_same_id == false  ? 1 : 0
  source                 = "./modules/pim"
  scope_id               = module.subscription.subscription_resource_id
  principal_id           = azuread_group.tf_group_netops[0].object_id
  role_definition_id     = local.netops_role_id
  request_type           = "AdminAssign"
  assignment_days        = 365
  assignment_type        = "eligable"
  mfa_required           = true
  justification_required = true
  ticket_required        = true
}

module "tf_pim_assignment_eligable_secops" {
  depends_on             = [module.subscription, time_sleep.wait_for_pim]
  count                  = var.BOOTSTRAP == false && var.role_assignment_enabled && var.BOOTSTRAP == false && var.paired_is_same_id == false  ? 1 : 0
  source                 = "./modules/pim"
  scope_id               = module.subscription.subscription_resource_id
  principal_id           = azuread_group.tf_group_secops[0].object_id
  role_definition_id     = local.secops_role_id
  request_type           = "AdminAssign"
  assignment_days        = 365
  assignment_type        = "eligable"
  mfa_required           = true
  justification_required = true
  ticket_required        = true
}

module "tf_pim_assignment_eligable_appowner_reader" {
  depends_on      = [module.subscription, time_sleep.wait_for_pim]
  count           = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false  ? 1 : 0
  source          = "./modules/pim"
  scope_id        = module.subscription.subscription_resource_id
  principal_id    = azuread_group.tf_group_appsupport[0].object_id
  role_definition = "Reader"
  request_type    = "AdminAssign"
  assignment_days = 90
  assignment_type = "permanent"
}

module "tf_pim_assignment_eligable_appowner" {
  depends_on             = [module.subscription, time_sleep.wait_for_pim]
  count                  = var.BOOTSTRAP == false && var.role_assignment_enabled && var.BOOTSTRAP == false && var.paired_is_same_id == false  ? 1 : 0
  source                 = "./modules/pim"
  scope_id               = module.subscription.subscription_resource_id
  principal_id           = azuread_group.tf_group_appsupport[0].object_id
  role_definition_id     = local.appowner_role_id
  request_type           = "AdminAssign"
  assignment_days        = 365
  assignment_type        = "eligable"
  mfa_required           = true
  justification_required = true
  ticket_required        = true
}


# Bastion Permissions

resource "azuread_group_member" "bastion_user_subowner" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false  ? 1 : 0
  group_object_id  = var.elz.bastion_users_group_ids[var.location]
  member_object_id = azuread_group.tf_group_owners[0].object_id
}

resource "azuread_group_member" "bastion_user_appsupport" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.paired_is_same_id == false  ? 1 : 0
  group_object_id  = var.elz.bastion_users_group_ids[var.location]
  member_object_id = azuread_group.tf_group_appsupport[0].object_id
}

# Managed Identities
module "managedidentities" {
  source     = "./modules/managedidentities"
  depends_on = [module.subscription]
  providers = {
    azurerm = azurem.subscription
    azuread = azuread
  }
  for_each               = var.BOOTSTRAP == false ? toset([]) : toset(var.managed_identities)
  location               = var.location
  resource_group_name    = azurerm_resource_group.core.name
  name_prefix            = local.workload_prefix
  pdns_contributor_group = var.elz.private_dns_group_id
  name                   = each.key
}

# Service principal
module "serviceprincipal" {
  source     = "./modules/serviceprincipal"
  depends_on = [module.subscription, module.cicdbase]
  providers = {
    azurerm = azurem.subscription
  }
  count                = var.create_sp && var.paired_is_same_id == false  ? 1 : 0
  BOOTSTRAP            = var.BOOTSTRAP
  location             = var.location
  name_prefix          = local.workload_short_prefix
  keyvault_enabled     = var.keyvault_enabled
  storage_enabled      = var.cicd_agent_enabled
  storage_account_id   = var.cicd_agent_enabled ? module.cicdbase[0].storage_account : null
  enable_rbac          = var.role_assignment_enabled
  devops_rbac_role_id  = var.elz.devopsrole_role_id
  private_dns_group_id = var.elz.private_dns_group_id
  enable_appdev        = var.cicd_enable_appdev
  keyvault_id          = var.keyvault_enabled ? module.keyvault[0].keyvault_id : null
  owners               = var.admin_owners
}

# Custom RBAC
# We need these delayed until the end, ensuring all resources are in place.

module "roleassignments" {
  source     = "./modules/roleassignment"
  depends_on = [module.subscription, module.cicdbase, module.network, module.keyvault, module.diagstorage, module.managedidentities, module.serviceprincipal]
  providers = {
    azurerm = azurem.subscription
  }
  for_each                     = local.role_assignments_map
  role_assignment_principal_id = each.value.principal_id
  role_assignment_definition   = each.value.definition
  role_assignment_scope        = each.value.scope
}

module "roleassignments_sp" {
  source = "./modules/roleassignment"
  providers = {
    azurerm = azurem.subscription
  }
  depends_on                   = [module.subscription, module.cicdbase, module.network, module.keyvault, module.diagstorage, module.managedidentities, module.serviceprincipal]
  for_each                     = local.role_assignments_map_sp
  role_assignment_principal_id = each.value.principal_id
  role_assignment_definition   = each.value.definition
  role_assignment_scope        = each.value.scope
}

module "roleassignments_mi" {
  source = "./modules/roleassignment"
  providers = {
    azurerm = azurem.subscription
  }
  depends_on                   = [module.subscription, module.cicdbase, module.network, module.keyvault, module.diagstorage, module.managedidentities, module.serviceprincipal]
  for_each                     = local.role_assignments_map_mi
  role_assignment_principal_id = each.value.principal_id
  role_assignment_definition   = each.value.definition
  role_assignment_scope        = each.value.scope
}
