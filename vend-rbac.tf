# Given this is a special account, we also need to uplift the managed identity to support vending activities.
# User.Read.All, Group.ReadWrite.All, RoleManagement.ReadWrite.Directory, AppRoleAssignment.ReadWrite.All, Application.Read.All (set by module) and Application.ReadWrite.OwnedBy (set by module)

data "azuread_application_published_app_ids" "well_known" {}

data "azuread_service_principal" "msgraph" {
  client_id = data.azuread_application_published_app_ids.well_known.result.MicrosoftGraph
}

resource "azuread_app_role_assignment" "user_reader" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["User.Read.All"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "group_admin" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Group.ReadWrite.All"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "role_admin" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["RoleManagement.ReadWrite.Directory"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "rolepolicy_admin" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["RoleManagementPolicy.ReadWrite.Directory"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "roleeligability_admin" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["RoleEligibilitySchedule.ReadWrite.Directory"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "app_role_readwrite" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["AppRoleAssignment.ReadWrite.All"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "accessreview_role_readwrite" {
  count               = var.no_resources ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["AccessReview.ReadWrite.All"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

resource "azuread_app_role_assignment" "pair_user_reader" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["User.Read.All"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "pair_group_admin" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Group.ReadWrite.All"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id 
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "pair_role_admin" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["RoleManagement.ReadWrite.Directory"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "pair_rolepolicy_admin" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["RoleManagementPolicy.ReadWrite.Directory"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "pair_roleeligability_admin" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["RoleEligibilitySchedule.ReadWrite.Directory"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "pair_app_role_readwrite" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["AppRoleAssignment.ReadWrite.All"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "pair_accessreview_role_readwrite" {
  count               = var.no_resources || var.create_paired == false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["AccessReview.ReadWrite.All"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

# For this workload, we  performing the relevant tasks within the Landing Zone heirarchy, which is special to this vending platform identity.

data "azurerm_management_group" "rootmg" {
  name = var.root_mg_id
}

locals {
  rbac_roles = ["Automation Contributor", "Network Contributor", "Monitoring Contributor", "Quota Request Operator", "Management Group Contributor", "User Access Administrator", "Cost Management Contributor", "Reader"]
}

resource "azurerm_role_assignment" "tf_mg_rbac" {
  for_each             = var.no_resources ? [] : toset(local.rbac_roles)
  provider             = azurerm.dns
  scope                = data.azurerm_management_group.rootmg.id
  role_definition_name = each.value
  principal_id         = module.subscription_resources[0].umi_client_principal_id
}

resource "azurerm_role_assignment" "pair_tf_mg_rbac" {
  for_each             = var.no_resources || var.create_paired == false ? [] : toset(local.rbac_roles)
  provider             = azurerm.dns
  scope                = data.azurerm_management_group.rootmg.id
  role_definition_name = each.value
  principal_id         = module.paired_subscription_resources[0].umi_client_principal_id
}
