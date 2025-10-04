// ASR DR Resources, configured from both subscriptions should it be required.

resource "random_uuid" "container_mapping" {
  keepers = {
    resource_group_name = var.resource_group_name
    vault_name = var.recovery_vault_name
    primary_fabric_name = var.primary_fabric_name
    primary_container = var.primary_container_name
    secondary_container = var.secondary_container_id
    policy   = var.replication_policy_id
  }
}

resource "random_uuid" "network_mapping" {
  keepers = {
    resource_group_name = var.resource_group_name
    vault_name = var.recovery_vault_name
    primary_fabric_name = var.primary_fabric_name
    secondary_fabric_name = var.secondary_fabric_name
    primary_network = var.primary_network_id
    secondary_network = var.secondary_network_id    
  }
}

resource "azurerm_site_recovery_protection_container_mapping" "container-mapping" {
  name                                      = random_uuid.container_mapping.result
  resource_group_name                       = var.resource_group_name
  recovery_vault_name                       = var.recovery_vault_name
  recovery_fabric_name                      = var.primary_fabric_name
  recovery_source_protection_container_name = var.primary_container_name
  recovery_target_protection_container_id   = var.secondary_container_id
  recovery_replication_policy_id            = var.replication_policy_id
}

resource "azurerm_site_recovery_network_mapping" "network-mapping" {
  name                        = random_uuid.network_mapping.result
  resource_group_name         = var.resource_group_name
  recovery_vault_name         = var.recovery_vault_name
  source_recovery_fabric_name = var.primary_fabric_name
  target_recovery_fabric_name = var.secondary_fabric_name
  source_network_id           = var.primary_network_id
  target_network_id           = var.secondary_network_id
}