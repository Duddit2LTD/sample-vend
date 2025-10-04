output "subscription_id" {
  value = module.subscription.subscription_id
}
output "subscription_name" {
  value = module.subscription.subscription_name
}

# RBAC groups
output "owner_group_name" {
  value = try(azuread_group.tf_group_owners[0].display_name, null)
}
output "owner_group_id" {
  value = try(azuread_group.tf_group_owners[0].object_id, null)
}
output "appsupport_group_name" {
  value = try(azuread_group.tf_group_appsupport[0].display_name, null)
}
output "appsupport_group_id" {
  value = try(azuread_group.tf_group_appsupport[0].object_id, null)
}
output "netops_group_name" {
  value = try(azuread_group.tf_group_netops[0].display_name, null)
}
output "netops_group_id" {
  value = try(azuread_group.tf_group_netops[0].object_id, null)
}
output "secops_group_name" {
  value = try(azuread_group.tf_group_secops[0].display_name, null)
}
output "secops_group_id" {
  value = try(azuread_group.tf_group_secops[0].object_id, null)
}

# Support Components
output "keyvault_rg" {
  value = azurerm_resource_group.core.name
}
output "keyvault_name" {
  value = try(module.keyvault[0].keyvault_name, null)
}
output "keyvault_id" {
  value = try(module.keyvault[0].keyvault_id, null)
}
output "keyvault_uri" {
  value = try(module.keyvault[0].keyvault_uri, null)
}
output "des_id" {
  value = try(module.diskencryptionset[0].des_id, null)
}
output "storage_cmk_key_name" {
  value = module.keyvault[0].storage_key_name
}

# Management Components
output "automation_subscription_id" {
  value = local.automation_subscription_id
}
output "automation_account_name" {
  value = local.automation_account_name
}
output "automation_resource_group_name" {
  value = local.automation_resource_group_name
}
output "automation_resource_id" {
  value = local.automation_resource_id
}
output "log_analytics_subscription_id" {
  value = local.log_analytics_subscription_id
}
output "log_analytics_resource_group_name" {
  value = local.log_analytics_resource_group_name
}
output "log_analytics_workspace_resource_id" {
  value = local.log_analytics_workspace_resource_id
}
output "log_analytics_workspace_id" {
  value = local.log_analytics_workspace_id
}
output "log_analytics_workspace_name" {
  value = local.log_analytics_workspace_name
}

# Network Components
output "network_resource_group" {
  value = try(module.network[0].spoke_resource_group_name, null)
}
output "network_vnet_name" {
  value = try(module.network[0].spoke_vnet_name, null)
}
output "network_vnet_id" {
  value = try(module.network[0].spoke_vnet_id, null)
}
output "network_privatelink_subnet_name" {
  value = try(module.network[0].spoke_plink_subnet_name, null)
}
output "network_privatelink_subnet_id" {
  value = try(module.network[0].spoke_plink_subnet_id, null)
}
output "network_security_group_name" {
  value = try(module.network[0].spoke_network_security_group_name, null)
}
output "network_security_group_id" {
  value = try(module.network[0].spoke_network_security_group_id, null)
}
output "network_route_table_name" {
  value = try(module.network[0].spoke_route_table_name, null)
}
output "network_route_table_id" {
  value = try(module.network[0].spoke_route_table_id, null)
}
output "network_asgs" {
  value = try(module.network[0].spoke_asgs, null)
}
output "network_firewall_ip" {
  value = lower(var.subscription_archetype) == "sandbox" ? null : var.hub_peering_enabled ? var.elz.connectivity[var.location].hub_router_ip : null
}

# CiCD / Service Principals
output "service_principal_client_id" {
  value = try(module.serviceprincipal[0].client_id, null)
}
output "service_principal_id" {
  value = try(module.serviceprincipal[0].service_principal_id, null)
}
output "service_principal_object_id" {
  value = try(module.serviceprincipal[0].object_id, null)
}
output "service_principal_client_secret" {
  value     = try(module.serviceprincipal[0].client_secret, null)
  sensitive = true
}
output "vmss_id" {
  value = try(module.cicdagent_vmss[0].vmss_id, null)
}
output "cicd_resource_group" {
  value = try(azurerm_resource_group.cicd[0].name, null)
}
output "cicd_setup_blobs" {
  value = try(module.cicdagent_vmss[0].setup_blobs, [])
}
output "umi_id" {
  value = try(module.cicdbase[0].umi_id, null)
}
output "umi_client_id" {
  value = try(module.cicdbase[0].umi_client_id, null)
}
output "umi_client_principal_id" {
  value = try(module.cicdbase[0].umi_client_principal_id, null)
}
output "storage_account_id" {
  value = try(module.cicdbase[0].storage_account_id, null)
}
output "storage_account_name" {
  value = try(module.cicdbase[0].storage_account_name, null)
}
output "storage_account_resource_group" {
  value = try(azurerm_resource_group.cicd[0].name, null)
}
output "storage_account_location" {
  value = try(module.cicdbase[0].storage_account_id, null) != null ? var.location : null
}

# Vault and site recovery outputs
output "rsv_group_name" {
  value = try(module.recovery[0].rsv_group_name, null)
}
output "rsv_vault_name" {
  value = try(module.recovery[0].rsv_name, null)
}
output "rsv__vault_id" {
  value = try(module.recovery[0].rsv_id, null)
}
output "rsv_fabric_primary_name" {
  value = try(module.recovery[0].fabric_primary_name, null)
}
output "rsv_fabric_secondary_name" {
  value = try(module.recovery[0].fabric_secondary_name, null)
}
output "rsv_container_primary_name" {
  value = try(module.recovery[0].container_primary_name, null)
}
output "rsv_container_secondary_id" {
  value = try(module.recovery[0].container_secondary_id, null)
}
output "rsv_replication_policy_id" {
  value = try(module.recovery[0].replication_policy_id, null)
}
output "rsv_replication_policy_name" {
  value = try(module.recovery[0].replication_policy_name, null)
}
output "rsv_replication_cache_id" {
  value = try(module.recovery[0].replication_cache_id, null)
}
