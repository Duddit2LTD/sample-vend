# Given this is a special account, we also need to uplift the managed identity to support vending activities.
# User.Read.All, Group.ReadWrite.All, RoleManagement.ReadWrite.Directory, AppRoleAssignment.ReadWrite.All, Application.Read.All (set by module) and Application.ReadWrite.OwnedBy (set by module)

data "azuread_application_published_app_ids" "well_known" {}

data "azuread_service_principal" "msgraph" {
  client_id = data.azuread_application_published_app_ids.well_known.result.MicrosoftGraph
}

resource "azuread_app_role_assignment" "user_reader" {
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["User.Read.All"]
  principal_object_id = module.vend.umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}
resource "azuread_app_role_assignment" "group_admin" {
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Group.Read.All"]
  principal_object_id = module.vend.umi_client_principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

# Grant pipeline access to the repo
resource "azuredevops_pipeline_authorization" "pipeline_repo" {
  count       = var.cicd_setup_ado_agent && var.cicd_agent_enabled ? 1 : 0
  project_id  = module.ado_project.project_id
  resource_id = module.ado_repovars.repo_id
  pipeline_id = module.vend.pipeline_id
  type        = "repository"
}

# Grant pipeline access to the global variable group
resource "azuredevops_pipeline_authorization" "pipeline_variablegroupglobal" {
  count       = var.cicd_setup_ado_agent && var.cicd_agent_enabled  ? 1 : 0
  project_id  = module.ado_project.project_id
  resource_id = module.ado_repovars.global_variable_group_id
  pipeline_id = module.vend.pipeline_id
  type        = "variablegroup"
}

