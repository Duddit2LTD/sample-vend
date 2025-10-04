module "naming_cicd" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([local.workload_prefix, "cicd"])
}

resource "azurerm_resource_group" "cicd" {
  count      = var.cicd_agent_enabled ? 1 : 0
  depends_on = [module.subscription]
  provider   = azurerm.subscription
  name       = module.naming_cicd.resource_group.name
  location   = var.location
  tags = merge(
    local.tags,
    {
      "description" = "CICD components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}

module "cicdbase" {
  count      = var.cicd_agent_enabled ? 1 : 0
  source     = "./modules/cicd-base"
  depends_on = [module.subscription, module.diagstorage]
  providers = {
    azurerm                     = azurerm.subscription
    azurerm.paired_subscription = azurerm.paired_subscription
  }
  BOOTSTRAP                   = var.BOOTSTRAP
  BOOTSTRAPPED                = var.BOOTSTRAPPED
  location                    = var.location
  resource_group_name         = azurerm_resource_group.cicd[0].name
  name_prefix                 = local.workload_short_prefix
  subnet_id                   = module.network[0].spoke_plink_subnet_id
  private_dns_zones           = var.elz.dns.zones
  keyvault_enabled            = var.keyvault_enabled
  enable_rbac                 = var.role_assignment_enabled
  devops_rbac_role_id         = var.elz.devopsrole_role_id
  private_dns_group_id        = var.elz.private_dns_group_id
  monitor_group_ids           = [var.elz.monitor_contributor_group_ids[module.region.location_cli], var.elz.monitor_contributor_group_ids[module.region.paired_location.location_cli]]
  enable_appdev               = var.cicd_enable_appdev
  enable_appdev_reader        = var.cicd_enable_appdev_reader
  keyvault_id                 = var.keyvault_enabled ? module.keyvault[0].keyvault_id : null
  keyvault_uri                = var.keyvault_enabled ? module.keyvault[0].keyvault_uri : null
  storage_key_name            = var.keyvault_enabled ? module.keyvault[0].storage_key_name : null
  tags                        = local.tags
  paired_storage_account      = var.paired_storage_account
  paired_storage_account_id   = var.paired_storage_account_id
  paired_storage_account_name = var.paired_storage_account_name
  enable_acr_access           = false
}

module "cicdagent_vmss" {
  count      = var.cicd_agent_enabled ? 1 : 0
  source     = "./modules/cicd-vmss"
  depends_on = [module.subscription, module.diagstorage, module.cicdbase]
  providers = {
    azurerm                     = azurerm.subscription
    azurerm.paired_subscription = azurerm.paired_subscription
  }
  location                = var.location
  resource_group_name     = azurerm_resource_group.cicd[0].name
  name_prefix             = local.workload_short_prefix
  subnet_id               = module.network[0].spoke_plink_subnet_id
  private_dns_zones       = var.elz.dns.zones
  asg_ids                 = [for asg in concat(["cicdagents"], var.cicd_agent_asgs) : lookup(module.network[0].spoke_asgs, "asg-${asg}", null)]
  keyvault_enabled        = var.keyvault_enabled
  keyvault_id             = var.keyvault_enabled ? module.keyvault[0].keyvault_id : null
  keyvault_uri            = var.keyvault_enabled ? module.keyvault[0].keyvault_uri : null
  des_id                  = var.keyvault_enabled ? module.diskencryptionset[0].des_id : null
  umi_id                  = module.cicdbase[0].umi_id
  umi_client_principal_id = module.cicdbase[0].umi_client_principal_id
  adminuser               = var.cicd_agent_adminuser
  sku                     = var.cicd_agent_sku
  ostype                  = var.cicd_agent_os
  source_image_id         = var.cicd_agent_image_id
  source_image_reference  = var.cicd_agent_image_reference
  setup_command           = var.cicd_agent_setup_cmd
  tags                    = local.tags
  paired_storage_account  = var.paired_storage_account
  setup_blobs             = var.cicd_agent_setup_blobs
  storage_account_id      = module.cicdbase[0].storage_account_id
  storage_account_name    = module.cicdbase[0].storage_account_name
}

/*
module "cicdcontainer" {
  count      = var.cicd_agent_enabled ? 1 : 0
  source     = "./modules/cicd-containers"
  depends_on = [module.subscription, module.diagstorage]
  providers = {
    azurerm                     = azurerm.subscription
    azurerm.paired_subscription = azurerm.paired_subscription
  }
  location                          = var.location
  resource_group_name               = azurerm_resource_group.cicd[0].name
  name_prefix                       = local.workload_short_prefix
  subnet_id                         = module.network[0].spoke_plink_subnet_id
  private_dns_zones                 = var.elz.dns.zones
  asg_ids                           = [for asg in concat(["cicdagents"], var.cicd_agent_asgs) : lookup(module.network[0].spoke_asgs, "asg-${asg}", null)]
  keyvault_enabled                  = var.keyvault_enabled
  keyvault_id                       = var.keyvault_enabled ? module.keyvault[0].keyvault_id : null
  keyvault_uri                      = var.keyvault_enabled ? module.keyvault[0].keyvault_uri : null
  des_id                            = var.keyvault_enabled ? module.keyvault[0].des_id : null
  storage_key_name                  = var.keyvault_enabled ? module.keyvault[0].storage_key_name : null
  tags                              = local.tags
  paired_storage_account            = var.paired_storage_account
  storage_account_id                = module.cicdbase[0].storage_account_id
  storage_account_name              = module.cicdbase[0].storage_account_name
  storage_primary_connection_string = module.cicdbase[0].storage_primary_connection_string
}
*/
