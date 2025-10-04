module "network" {
  count      = var.virtual_network_enabled ? 1 : 0
  source     = "./modules/vnet"
  depends_on = [module.subscription, module.diagstorage]
  providers = {
    azurerm     = azurem.subscription
    azurerm.hub = azurerm.hub
    azurerm.dns = azurerm.dns
  }
  vnet_address_space                  = var.virtual_network_address_space
  private_link_subnet_size            = var.private_link_subnet_size
  private_link_subnet_override        = var.private_link_subnet_override
  vwan_hub_id                         = lower(var.subscription_archetype) == "sandbox" ? null : var.hub_peering_enabled ? var.elz.connectivity[var.location].vwanhub_id : null
  hub_vnet_id                         = lower(var.subscription_archetype) == "sandbox" ? null : var.hub_peering_enabled ? var.elz.connectivity[var.location].hub_vnet_id : null
  hub_router_ip                       = lower(var.subscription_archetype) == "sandbox" ? null : var.hub_peering_enabled ? var.elz.connectivity[var.location].hub_router_ip : null
  location                            = var.location
  ddos_id                             = try(var.elz.ddos, null)
  bastion_resource_group_name         = lower(var.subscription_archetype) == "sandbox" && var.elz.connectivity[var.location].bastion_vnet_id == var.elz.connectivity[var.location].hub_vnet_id ? "" : var.elz.connectivity[var.location].bastion_resource_group_name
  bastion_vnet_name                   = lower(var.subscription_archetype) == "sandbox" && var.elz.connectivity[var.location].bastion_vnet_id == var.elz.connectivity[var.location].hub_vnet_id ? "" : var.elz.connectivity[var.location].bastion_vnet_name 
  bastion_vnet_id                     = lower(var.subscription_archetype) == "sandbox" && var.elz.connectivity[var.location].bastion_vnet_id == var.elz.connectivity[var.location].hub_vnet_id ? "" : var.elz.connectivity[var.location].bastion_vnet_id
  dnsservers                          = coalesce(var.dnsservers, var.elz.identity.adcs[var.location]) 
  adcservers                          = var.elz.identity.adcs[var.location]
  deploy_nsg_baseline                 = var.deploy_nsg_baseline
  baseline_ordinal                    = var.nsg_baseline_start_ordinal
  custom_nsg_rules                    = var.custom_nsg_rules
  pdns_zones                          = var.link_pdns ? var.elz.dns : null
  name_prefix                         = local.workload_prefix
  network_watcher_enabled             = var.network_watcher_enabled
  flow_logs_storage_account_id        = var.network_watcher_enabled ? module.diagstorage[0].storage_account_id : null
  log_analytics_workspace_resource_id = local.log_analytics_workspace_resource_id
  log_analytics_workspace_id          = local.log_analytics_workspace_id
  log_analytics_workspace_region      = local.log_analytics_workspace_region
  tags                                = local.tags
  use_1918_routes                     = var.use_1918_routes
  create_watcher_rg                   = var.paired_is_same_id == false
}



