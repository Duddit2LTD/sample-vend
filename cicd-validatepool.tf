# Creates a validation vmss pool to run code validation, no permissions, just a worker.

locals {
  workload_prefix_validate = "eun-cicd-scans"
}

resource "azurerm_user_assigned_identity" "cicdvalidate_vmss" {
  provider            = azurerm.subscription
  location            = var.location
  resource_group_name = module.subscription_resources[0].cicd_resource_group
  name                = "${local.workload_prefix_validate}-umi"
  tags = merge(
    var.tags,
    {
      "description" = "Validation Pool Identity",
      "component"   = "CICD"
  })
}

resource "azurerm_role_assignment" "tf_validate_umi" {
  provider             = azurerm.subscription
  scope                = module.subscription_resources[0].storage_account_id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.cicdvalidate_vmss.principal_id
}

module "cicdvalidate_vmss" {
  count      = var.cicd_agent_enabled ? 1 : 0
  source     = "./modules/vend-resources/modules/cicd-vmss"
  depends_on = [module.subscription_resources, azurerm_role_assignment.tf_validate_umi]
  providers = {
    azurerm                     = azurerm.subscription
    azurerm.paired_subscription = azurerm.paired_subscription
  }
  location                = var.location
  resource_group_name     = module.subscription_resources[0].cicd_resource_group
  name_prefix             = local.workload_prefix_validate
  subnet_id               = module.subscription_resources[0].network_privatelink_subnet_id
  private_dns_zones       = local.core_data.dns.zones
  asg_ids                 = []
  keyvault_enabled        = var.keyvault_enabled
  keyvault_id             = var.keyvault_enabled ? module.subscription_resources[0].keyvault_id : null
  keyvault_uri            = var.keyvault_enabled ? module.subscription_resources[0].keyvault_uri : null
  des_id                  = var.keyvault_enabled ? module.subscription_resources[0].des_id : null
  umi_id                  = azurerm_user_assigned_identity.cicdvalidate_vmss.id
  umi_client_principal_id = azurerm_user_assigned_identity.cicdvalidate_vmss.principal_id
  adminuser               = var.cicd_agent_adminuser
  sku                     = var.cicd_agent_sku
  ostype                  = var.cicd_agent_os
  source_image_id         = var.cicd_agent_image_id
  source_image_reference  = var.cicd_agent_image_reference
  setup_command           = null
  tags = merge(
    var.tags,
    {
      "description" = "CICD components for code validation",
      "component"   = "CICD"
  })
  paired_storage_account = true
  setup_blobs            = module.subscription_resources[0].cicd_setup_blobs
  storage_account_id     = module.subscription_resources[0].storage_account_id
  storage_account_name   = module.subscription_resources[0].storage_account_name
}

resource "azuredevops_elastic_pool" "validatepool" {
  count                  = var.cicd_agent_enabled ? 1 : 0
  name                   = "CICD Terraform Validation Pool"
  service_endpoint_id    = module.ado_agent[0].service_connection_id
  service_endpoint_scope = data.azuredevops_project.ado_project.id
  desired_idle           = 2
  max_capacity           = 5
  azure_resource_id      = module.cicdvalidate_vmss[0].vmss_id
}

# Onboard legacy lz's which have not been recently vended.
data "azuredevops_project" "existingprojects" {
  for_each      = var.cicd_agent_enabled ? toset([data.azuredevops_project.ado_project.name, "Templates and Modules", "Finance", "LegalTools", "elite3e", "Cube-Platform", "Intapp", "API Management", "ITServices", "HumanResources"]) : toset([])
  name = each.key
}

resource "azuredevops_agent_queue" "validatepool" {
  for_each      = var.cicd_agent_enabled ? data.azuredevops_project.existingprojects : {}
  project_id    = each.value.project_id
  agent_pool_id = azuredevops_elastic_pool.validatepool[0].id
  lifecycle {
    ignore_changes = [agent_pool_id]
  }
}
