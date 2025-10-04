data "azuread_application_published_app_ids" "well_known" {}

data "azuread_service_principal" "msgraph" {
  client_id = data.azuread_application_published_app_ids.well_known.result.MicrosoftGraph
}

resource "azuread_app_role_assignment" "user_reader_primary" {
  count               = var.no_resources || var.role_assignment_enabled==false || var.cicd_agent_enabled==false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["User.Read.All"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "group_reader_primary" {
  count               = var.no_resources || var.role_assignment_enabled==false || var.cicd_agent_enabled==false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Group.Read.All"]
  principal_object_id = module.subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

resource "azuread_app_role_assignment" "user_reader_secondary" {
  count               = var.no_resources || var.create_paired !=true || var.role_assignment_enabled==false || var.cicd_agent_enabled==false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["User.Read.All"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "group_reader_secondary" {
  count               = var.no_resources || var.create_paired !=true || var.role_assignment_enabled==false || var.cicd_agent_enabled==false ? 0 : 1 
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Group.Read.All"]
  principal_object_id = module.paired_subscription_resources[0].umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

resource "azuread_group" "tf_group_adogroups" {
  for_each           = var.global_setup ? var.ado_target_project_teams : {} 
  display_name       = "${var.company_prefix}-${local.workload}-(${each.key})"
  description        = each.value.description
  mail_enabled       = false
  security_enabled   = true
  assignable_to_role = false
  owners             = concat([data.azuread_client_config.current.object_id], var.ado_target_project_admins)
  # wait 60s for server replication before permitting later operations
  provisioner "local-exec" {
    command = "sleep 90"
  }
}

# Cross Region bastion support.

resource "azuread_group_member" "bastion_user_crossregion_owner" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.create_paired && var.paired_subscription_id == var.subscription_id ? 1 : 0
  group_object_id  = local.core_data.bastion_users_group_ids[module.region.paired_location.location_cli]
  member_object_id = module.subscription_resources[0].owner_group_id
}

resource "azuread_group_member" "bastion_user_crossregion_appsuport" {
  count            = var.BOOTSTRAP == false && var.role_assignment_enabled && var.create_paired && var.paired_subscription_id == var.subscription_id ? 1 : 0
  group_object_id  = local.core_data.bastion_users_group_ids[module.region.paired_location.location_cli]
  member_object_id = module.subscription_resources[0].appsupport_group_id
}
