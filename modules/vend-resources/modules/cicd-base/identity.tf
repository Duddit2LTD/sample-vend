# Get the configuration of the AzureRM provider
data "azurerm_subscription" "current" {}

# Devops managed identity roles and permissions
resource "azurerm_user_assigned_identity" "tf_cicdpool_uami" {
  name                = "${module.naming_cicd.linux_virtual_machine_scale_set.name}-uami"
  resource_group_name = var.resource_group_name
  location            = module.region.location
  tags = merge(
    var.tags,
    {
      "description" = "Identity used by CICD operations",
      "component"   = "${var.name_prefix}"
  })    
}

resource "azuread_group_member" "adgroup_pdns_contributor" {
  count            = var.enable_rbac ? 1 : 0
  group_object_id  = var.private_dns_group_id
  member_object_id = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
}

resource "azuread_group_member" "adgroup_monitor_contributor" {
  for_each = var.enable_rbac ? toset(var.monitor_group_ids) : toset([])
  group_object_id  = each.key
  member_object_id = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
}

data "azurerm_role_definition" "ado_rbac_role" {
  role_definition_id = var.devops_rbac_role_id
}

data "azurerm_role_definition" "owner" {
  name = "Owner"
}

resource "azurerm_role_assignment" "umi_sub_rbac" {
  count              = var.enable_rbac && var.BOOTSTRAP == false && var.BOOTSTRAPPED >= 2 ? 1 : 0
  scope              = data.azurerm_subscription.current.id
  role_definition_id = data.azurerm_role_definition.ado_rbac_role.id
  principal_id       = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
  # Due to the way the roledef gets changed, this resource will re-apply each time.  The root guid remains solid in the evironment, so its safe to lifecycle ignore this.
  lifecycle {
    ignore_changes = [role_definition_id,scope]
  }
}

resource "random_uuid" "umi_sub_rbac_bootstrap" {}

resource "azapi_resource_action" "umi_sub_rbac_bootstrap" {
  count       = var.enable_rbac && var.BOOTSTRAP == true ? 1 : 0
  type        = "Microsoft.Authorization/roleAssignments@2022-04-01"
  resource_id = "/subscriptions/${data.azurerm_subscription.current.subscription_id}/providers/Microsoft.Authorization/roleAssignments/${random_uuid.umi_sub_rbac_bootstrap.result}"
  method      = "PUT"
  body = jsonencode({
    properties = {
      description = "Retained owner permission for bootstrapped cicd platform"
      principalId = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
      principalType = "ServicePrincipal"
      roleDefinitionId = data.azurerm_role_definition.owner.id
    }
  })
}

/*
resource "azapi_resource_action" "umi_sub_rbac_bootstrap_purge" {
  depends_on  = [azapi_resource_action.umi_sub_rbac_bootstrap, azurerm_role_assignment.umi_sub_rbac]
  count       = var.enable_rbac && var.BOOTSTRAP == false && var.BOOTSTRAPPED >= 3 ? 1 : 0
  type        = "Microsoft.Authorization/roleAssignments@2022-04-01"
  resource_id = "/subscriptions/${data.azurerm_subscription.current.subscription_id}/providers/Microsoft.Authorization/roleAssignments/${random_uuid.umi_sub_rbac_bootstrap.result}"
  method      = "DELETE"
  lifecycle {
    replace_triggered_by = [ azapi_resource_action.umi_sub_rbac_bootstrap ]
  }
}
*/

data "azuread_application_published_app_ids" "well_known" {}

data "azuread_service_principal" "msgraph" {
  client_id = data.azuread_application_published_app_ids.well_known.result.MicrosoftGraph
}

resource "azuread_app_role_assignment" "app_dev" {
  count               = var.enable_appdev ? 1 : 0
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Application.ReadWrite.OwnedBy"]
  principal_object_id = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
  lifecycle {
    ignore_changes = [app_role_id, resource_object_id]
  }
}

resource "azuread_app_role_assignment" "app_dev_read" {
  count               = var.enable_appdev_reader ? 1 : 0
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Application.Read.All"]
  principal_object_id = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
  lifecycle {
    ignore_changes = [app_role_id, resource_object_id]
  }
}

