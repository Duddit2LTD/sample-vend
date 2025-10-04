# AD setup
data "azuread_client_config" "current" {}

# Get the configuration of the AzureRM provider
data "azurerm_subscription" "current" {}

# Setup the region configuration
module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

locals {
  owners = concat([data.azuread_client_config.current.object_id], var.owners)
}

# Devops VMSS Service Principle Configuration

resource "azuread_application" "tf_devops_principal_cicd_app" {
  display_name = "devops-${var.name_prefix}-${module.region.location_cli}"
  owners       = local.owners
}

resource "azuread_service_principal" "tf_devops_principle_cicd_principal" {
  client_id                    = azuread_application.tf_devops_principal_cicd_app.client_id
  app_role_assignment_required = false
  owners                       = local.owners
}

resource "azuread_service_principal_password" "tf_devops_principle_cicd_principal_secret" {
  service_principal_id = azuread_service_principal.tf_devops_principle_cicd_principal.id
}

## RBAC for the service principle to be useful
resource "azuread_group_member" "adgroup_pdns_contributor" {
  count            = var.enable_rbac ? 1 : 0
  group_object_id  = var.private_dns_group_id
  member_object_id = azuread_service_principal.tf_devops_principle_cicd_principal.id
}

data "azurerm_role_definition" "ado_rbac_role" {
  count              = var.enable_rbac && var.BOOTSTRAP == false ? 1 : 0
  role_definition_id = var.devops_rbac_role_id
}

resource "azurerm_role_assignment" "umi_sub_rbac" {
  count              = var.enable_rbac && var.BOOTSTRAP == false ? 1 : 0
  scope              = data.azurerm_subscription.current.id
  role_definition_id = data.azurerm_role_definition.ado_rbac_role[0].id
  principal_id       = azuread_service_principal.tf_devops_principle_cicd_principal.id
}

resource "azurerm_role_assignment" "umi_sub_rbac_bootstrap" {
  count                = var.enable_rbac && var.BOOTSTRAP == true ? 1 : 0
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Owner"
  principal_id         = azuread_service_principal.tf_devops_principle_cicd_principal.id
}

resource "azuread_directory_role" "app_dev" {
  display_name = "Application Developer"
}

resource "azuread_directory_role_assignment" "app_dev" {
  count               = var.enable_rbac && var.enable_appdev ? 1 : 0
  role_id             = azuread_directory_role.app_dev.template_id
  principal_object_id = azuread_service_principal.tf_devops_principle_cicd_principal.id
}

// RBAC for any storage
resource "azurerm_role_assignment" "tf_umi_sto_rbac" {
  count                = var.enable_rbac && var.storage_enabled ? 1 : 0
  scope                = var.storage_account_id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azuread_service_principal.tf_devops_principle_cicd_principal.id
}
