output "rsv_name" {
    value = azurerm_recovery_services_vault.vault.name
}

output "rsv_id" {
    value = azurerm_recovery_services_vault.vault.id
}

output "fabric_primary_name" {
    value = try(azurerm_site_recovery_fabric.fabric_primary[0].name,null)
}

output "fabric_secondary_name" {
    value = try(azurerm_site_recovery_fabric.fabric_secondary[0].name,null)
}

output "container_primary_name" {
    value = try(azurerm_site_recovery_protection_container.pc_primary[0].name,null)
}

output "container_secondary_id" {
    value = try(azurerm_site_recovery_protection_container.pc_secondary[0].id,null)
}

output "replication_policy_id" {
    value = try(azurerm_site_recovery_replication_policy.policy[0].id,null)
}

output "replication_policy_name" {
    value = try(azurerm_site_recovery_replication_policy.policy[0].name,null)
}

output "replication_cache_id" {
    value = try(azurerm_storage_account.tf_sto_cache[0].id,null)
}
output "rsv_group_name" {
    value = azurerm_resource_group.recovery.name
}