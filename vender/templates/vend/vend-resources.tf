# The environments vend

module "subscription" {
  count                            = var.no_resources ? 0 : 1
  source                           = "./modules/vend-subscription"
  subscription_id                  = try(data.terraform_remote_state.base[0].outputs.subscriptions[var.workload_environment].subscription_id,var.subscription_id != "" ? var.subscription_id : local.core_data.dns.subscription_id )
  subscription_alias_name          = local.subscription_name
  subscription_display_name        = local.subscription_name
  subscription_workload            = local.subscription_type
  billing_account_name             = local.core_data.billing.billing_account_name
  billing_profile_name             = local.core_data.billing.billing_profile_name
  invoice_section_name             = local.core_data.billing.invoice_section_name
  enrollment_account_name          = local.core_data.billing.enrollment_account_name
  customer_name                    = local.core_data.billing.customer_account_name
  subscription_management_group_id = var.BOOTSTRAP ? "" : lookup(local.submgs, lower(var.subscription_archetype), var.subscription_archetype)
  decomission_management_group_id  = local.core_data.decomission_management_group
}

module "paired_subscription" {
  depends_on                       = [module.subscription]
  count                            = var.no_resources == false && var.create_paired ? 1 : 0
  source                           = "./modules/vend-subscription"
  subscription_id                  = try(data.terraform_remote_state.base[0].outputs.subscriptions[var.workload_environment].subscription_id, var.paired_subscription_id != "" ? var.paired_subscription_id : local.core_data.dns.subscription_id )
  subscription_alias_name          = local.paired_subscription_name
  subscription_display_name        = local.paired_subscription_name
  subscription_workload            = local.subscription_type
  billing_account_name             = local.core_data.billing.billing_account_name
  billing_profile_name             = local.core_data.billing.billing_profile_name
  invoice_section_name             = local.core_data.billing.invoice_section_name
  enrollment_account_name          = local.core_data.billing.enrollment_account_name
  customer_name                    = local.core_data.billing.customer_account_name
  subscription_management_group_id = var.BOOTSTRAP || var.subscription_id == var.paired_subscription_id ? "" : lookup(local.submgs, lower(var.subscription_archetype), var.subscription_archetype)
  decomission_management_group_id  = local.core_data.decomission_management_group
}

module "ipam_vnet" {
  count      = var.no_resources == false && var.virtual_network_enabled ? 1 : 0
  source = "./modules/ipam"
  address_space = var.virtual_network_address_space
  production = local.subscription_type == "Production"
  regional_site_code = local.core_data.connectivity[module.region.location_cli].ipam_sitename
  regional_country_code = local.core_data.connectivity[module.region.location_cli].ipam_sitecode
  regional_prod_cidr = local.core_data.connectivity[module.region.location_cli].ipam_prod_cidr
  regional_nonprod_cidr = local.core_data.connectivity[module.region.location_cli].ipam_nonprod_cidr
  network_name = local.vnet_name
}

module "ipam_vnet_paired" {
  count      = var.no_resources == false && var.virtual_network_enabled && var.create_paired ? 1 : 0
  source = "./modules/ipam"
  address_space = var.paired_virtual_network_address_space
  production = local.subscription_type == "Production"
  regional_site_code = local.core_data.connectivity[module.region.paired_location.location_cli].ipam_sitename
  regional_country_code = local.core_data.connectivity[module.region.paired_location.location_cli].ipam_sitecode
  regional_prod_cidr = local.core_data.connectivity[module.region.paired_location.location_cli].ipam_prod_cidr
  regional_nonprod_cidr = local.core_data.connectivity[module.region.paired_location.location_cli].ipam_nonprod_cidr
  network_name = local.vnet_name
}

module "subscription_resources" {
  depends_on = [ module.subscription ]
  count      = var.no_resources ? 0 : 1
  source     = "./modules/vend-resources"
  providers = {
    azurerm.subscription        = azurerm.subscription
    azurerm.paired_subscription = azurerm.paired_subscription
    azurerm.hub                 = azurerm.hub
    azurerm.man                 = azurerm.man
    azurerm.dns                 = azurerm.dns
    azuread                     = azuread
    azapi                       = azapi
    azuredevops                 = azuredevops
  }

  BOOTSTRAP    = var.BOOTSTRAP
  BOOTSTRAPPED = coalesce(var.BOOTSTRAPPED,0)
  BUILDAGENT   = var.BUILDAGENT
  
  elz          = local.core_data

  location             = module.region.location_cli
  workload_name        = local.workload
  workload_environment = var.workload_environment

  subscription_id        = module.subscription[0].subscription_id
  subscription_type      = var.subscription_type
  subscription_archetype = var.subscription_archetype
  subscription_budget    = var.subscription_budget
  subscription_workload  = var.subscription_workload

  company_prefix = var.company_prefix

  tags = var.tags

  keyvault_enabled = var.keyvault_enabled
  keyvault_sku     = var.keyvault_sku
  des_enabled      = var.des_enabled

  alert_webhooks = var.alert_webhooks
  alert_emails   = var.alert_emails

  virtual_network_enabled       = var.virtual_network_enabled
  virtual_network_address_space = try(module.ipam_vnet[0].reservation,"")
  private_link_subnet_size      = var.private_link_subnet_size
  private_link_subnet_override  = var.private_link_subnet_override
  link_pdns                     = var.link_pdns
  dnsservers                    = var.dnsservers
  hub_peering_enabled           = var.hub_peering_enabled
  network_watcher_enabled       = var.network_watcher_enabled
  deploy_nsg_baseline           = var.deploy_nsg_baseline
  nsg_baseline_start_ordinal    = var.nsg_baseline_start_ordinal
  custom_nsg_rules              = var.custom_nsg_rules
  use_1918_routes               = var.use_1918_routes

  role_assignment_enabled = var.role_assignment_enabled
  managed_identities      = var.managed_identities
  subscription_owners     = var.subscription_owners
  admin_owners            = var.admin_owners
  role_assignments        = var.role_assignments

  create_sp         = var.create_sp
  role_appowner_id  = var.role_appowner_id
  role_netops_id    = var.role_netops_id
  role_secops_id    = var.role_secops_id
  role_subowners_id = var.role_subowners_id

  cicd_agent_enabled         = var.cicd_agent_enabled
  cicd_agent_adminuser       = var.cicd_agent_adminuser
  cicd_agent_sku             = var.cicd_agent_sku
  cicd_agent_os              = var.cicd_agent_os
  cicd_agent_asgs            = var.cicd_agent_asgs
  cicd_agent_image_id        = var.cicd_agent_image_id
  cicd_agent_image_reference = var.cicd_agent_image_reference
  cicd_enable_appdev         = var.cicd_enable_appdev
  cicd_enable_appdev_reader  = var.cicd_enable_appdev_reader

  create_rsv_backup        = var.recovery_create_rsv_backup
  create_rsv_asr           = var.recovery_create_rsv_asr
  rsv_use_private_endpoint = var.rsv_use_private_endpoint && (var.virtual_network_enabled && var.private_link_subnet_size != 0)
  backup_policies_vm       = var.rsv_backup_policies_vm
}


module "paired_subscription_resources" {
  depends_on = [ module.subscription, module.paired_subscription]
  count      = var.no_resources == false && var.create_paired ? 1 : 0
  source     = "./modules/vend-resources"
  providers = {
    azurerm.subscription        = azurerm.paired_subscription
    azurerm.paired_subscription = azurerm.subscription
    azurerm.hub                 = azurerm.hub_pair
    azurerm.man                 = azurerm.man_pair
    azurerm.dns                 = azurerm.dns
    azuread                     = azuread
    azapi                       = azapi
    azuredevops                 = azuredevops
  }

  BOOTSTRAP    = var.BOOTSTRAP
  BOOTSTRAPPED = coalesce(var.BOOTSTRAPPED,0)
  BUILDAGENT   = var.BUILDAGENT

  elz          = local.core_data

  location             = module.region.paired_location.location_cli
  workload_name        = local.workload
  workload_environment = var.workload_environment

  subscription_id        = module.paired_subscription[0].subscription_id
  paired_is_same_id      = module.subscription[0].subscription_id == module.paired_subscription[0].subscription_id
  subscription_type      = var.subscription_type
  subscription_archetype = var.subscription_archetype
  subscription_budget    = var.subscription_budget
  subscription_workload  = var.subscription_workload

  company_prefix = var.company_prefix

  tags = var.tags

  keyvault_enabled = var.keyvault_enabled
  keyvault_sku     = var.keyvault_sku
  des_enabled      = var.des_enabled

  alert_webhooks = var.alert_webhooks
  alert_emails   = var.alert_emails

  virtual_network_enabled       = var.virtual_network_enabled
  virtual_network_address_space = try(module.ipam_vnet_paired[0].reservation,"")
  private_link_subnet_size      = var.private_link_subnet_size
  private_link_subnet_override  = var.private_link_subnet_override
  link_pdns                     = var.link_pdns
  dnsservers                    = var.dnsservers
  hub_peering_enabled           = var.hub_peering_enabled
  network_watcher_enabled       = var.network_watcher_enabled
  deploy_nsg_baseline           = var.deploy_nsg_baseline
  nsg_baseline_start_ordinal    = var.nsg_baseline_start_ordinal
  custom_nsg_rules              = var.custom_nsg_rules
  use_1918_routes               = var.use_1918_routes

  role_assignment_enabled = var.role_assignment_enabled
  managed_identities      = var.managed_identities
  subscription_owners     = var.subscription_owners
  admin_owners            = var.admin_owners
  role_assignments        = var.role_assignments

  create_sp         = var.create_sp
  role_appowner_id  = var.role_appowner_id
  role_netops_id    = var.role_netops_id
  role_secops_id    = var.role_secops_id
  role_subowners_id = var.role_subowners_id

  cicd_agent_enabled         = var.cicd_agent_enabled
  cicd_agent_adminuser       = var.cicd_agent_adminuser
  cicd_agent_sku             = var.cicd_agent_sku
  cicd_agent_os              = var.cicd_agent_os
  cicd_agent_asgs            = var.cicd_agent_asgs
  cicd_agent_image_id        = var.cicd_agent_image_id
  cicd_agent_image_reference = var.cicd_agent_image_reference
  cicd_enable_appdev         = var.cicd_enable_appdev
  cicd_enable_appdev_reader  = var.cicd_enable_appdev_reader

  create_rsv_backup        = var.recovery_create_rsv_backup
  create_rsv_asr           = var.recovery_create_rsv_asr
  rsv_use_private_endpoint = var.rsv_use_private_endpoint && (var.virtual_network_enabled && var.private_link_subnet_size != 0)
  backup_policies_vm       = var.rsv_backup_policies_vm

  paired_storage_account      = true
  cicd_agent_setup_blobs      = module.subscription_resources[0].cicd_setup_blobs  
  paired_storage_account_id   = module.subscription_resources[0].storage_account_id
  paired_storage_account_name = module.subscription_resources[0].storage_account_name
}


module "asr_resources_primary" {
  source = "./modules/vend-asr-mapping"
  count  = var.no_resources == false && var.create_paired && var.recovery_create_rsv_asr && var.virtual_network_enabled ? 1 : 0
  #depends_on = [module.subscription_resources, module.paired_subscription_resources]
  providers = {
    azurerm = azurerm.subscription
  }
  resource_group_name    = module.subscription_resources[0].rsv_group_name
  recovery_vault_name    = module.subscription_resources[0].rsv_vault_name
  primary_fabric_name    = module.subscription_resources[0].rsv_fabric_primary_name
  secondary_fabric_name  = module.subscription_resources[0].rsv_fabric_secondary_name
  primary_container_name = module.subscription_resources[0].rsv_container_primary_name
  secondary_container_id = module.paired_subscription_resources[0].rsv_container_secondary_id
  replication_policy_id  = module.subscription_resources[0].rsv_replication_policy_id
  primary_network_id     = module.subscription_resources[0].network_vnet_id
  secondary_network_id   = module.paired_subscription_resources[0].network_vnet_id
}

module "asr_resources_paired" {
  source = "./modules/vend-asr-mapping"
  count  = var.no_resources == false && var.create_paired && var.recovery_create_rsv_asr && var.virtual_network_enabled ? 1 : 0
  #depends_on = [module.subscription_resources, module.paired_subscription_resources]
  providers = {
    azurerm = azurerm.paired_subscription
  }
  resource_group_name    = module.paired_subscription_resources[0].rsv_group_name
  recovery_vault_name    = module.paired_subscription_resources[0].rsv_vault_name
  primary_fabric_name    = module.paired_subscription_resources[0].rsv_fabric_primary_name
  secondary_fabric_name  = module.paired_subscription_resources[0].rsv_fabric_secondary_name
  primary_container_name = module.paired_subscription_resources[0].rsv_container_primary_name
  secondary_container_id = module.subscription_resources[0].rsv_container_secondary_id
  replication_policy_id  = module.paired_subscription_resources[0].rsv_replication_policy_id
  primary_network_id     = module.paired_subscription_resources[0].network_vnet_id
  secondary_network_id   = module.subscription_resources[0].network_vnet_id
}


