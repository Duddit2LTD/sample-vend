module "region" {
  # checkov:skip=CKV_TF_1: No Module Hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

module "naming" {
  # checkov:skip=CKV_TF_1: No Module Hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix), "recovery"])
}

resource "azurerm_resource_group" "recovery" {
  name     = module.naming.resource_group.name
  location = var.location
  tags = merge(
    var.tags,
    {
      "description" = "Recovery components for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
}

resource "azurerm_resource_group" "azure_rg" {
  name     = "AzureBackupRG_${lower(module.region.location_cli)}_1"
  location = var.location
  tags = merge(
    var.tags,
    {
      "description" = "Backup data for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
}


resource "azurerm_recovery_services_vault" "vault" {
  name                          = module.naming.recovery_services_vault.name
  location                      = module.region.location
  resource_group_name           = azurerm_resource_group.recovery.name
  sku                           = "Standard"
  storage_mode_type             = "GeoRedundant"
  public_network_access_enabled = false
  identity {
    type = "SystemAssigned"
  }
  dynamic "encryption" {
    for_each = var.rsv_key_uri != null ? range(1) : range(0)
    iterator = v
    content {
      key_id                            = var.rsv_key_uri
      infrastructure_encryption_enabled = true
      use_system_assigned_identity      = true
    }
  }
  cross_region_restore_enabled       = true
  soft_delete_enabled                = true
  classic_vmware_replication_enabled = false
  monitoring {
    alerts_for_all_job_failures_enabled            = true
    alerts_for_critical_operation_failures_enabled = true
  }
  tags = merge(var.tags,
    {
      "description" = "Recovery Services Vault for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
  timeouts {
    create = "30m"
    read   = "30m"
  }
}

// Assign the permissions required to support the vault access to keyvault key for cmk
resource "azurerm_role_assignment" "rsv_keyvault_rbac" {
  count                = var.create_cmk ? 1 : 0
  scope                = var.rsv_key_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_recovery_services_vault.vault.identity[0].principal_id
}

resource "azurerm_storage_account" "tf_sto_cache" {
  # checkov:skip=CKV_AZURE_33: Storage account won't have queues, and this triggers a key error attempting to set logging policy via AzureRM
  # checkov:skip=CKV2_AZURE_1: CMK is done via AZAPI
  # checkov:skip=CKV_AZURE_206: No replication needed for a cache account
  # checkov:skip=CKV2_AZURE_33: No pep needed for a cache account
  # checkov:skip=CKV2_AZURE_40: RSVs use sas and key based authentication 
  count                             = var.create_asr ? 1 : 0
  name                              = replace(substr(sha256("${module.naming.storage_account.name_unique}"),0,23) , "-", "") 
  resource_group_name               = azurerm_resource_group.recovery.name
  location                          = module.region.location
  account_tier                      = "Standard"
  account_kind                      = "StorageV2"
  account_replication_type          = "LRS"
  public_network_access_enabled     = false
  https_traffic_only_enabled        = true
  cross_tenant_replication_enabled  = false
  infrastructure_encryption_enabled = true
  shared_access_key_enabled         = true
  min_tls_version                   = "TLS1_2"
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }
  allow_nested_items_to_be_public = false
  identity {
    type = "SystemAssigned"
  }
  sas_policy {
    expiration_period = "90.00:00:00"
    expiration_action = "Log"
  }
  tags = merge(
    var.tags,
    {
      "description" = "Storage Account used by azure site recovery for cache data.",
      "component"   = "${var.name_prefix}"
  })

  lifecycle {
    ignore_changes = [
      customer_managed_key
    ]
  }
}

resource "azurerm_role_assignment" "tf_storage_keyvault_rbac" {
  count                = var.create_asr && var.create_cmk ? 1 : 0
  scope                = "${var.keyvault_id}/keys/${var.storage_key_name}"
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_storage_account.tf_sto_cache[0].identity[0].principal_id
}

resource "azapi_resource_action" "cmk_storageaccount" {
  count       = var.create_asr && var.create_cmk ? 1 : 0
  type        = "Microsoft.Storage/storageAccounts@2021-09-01"
  resource_id = azurerm_storage_account.tf_sto_cache[0].id
  method      = "PATCH"
  depends_on = [
    azurerm_storage_account.tf_sto_cache,
    azurerm_role_assignment.tf_storage_keyvault_rbac
  ]
  body = jsonencode({
    properties = {
      encryption = {
        keySource = "Microsoft.Keyvault"
        services = {
          blob = {
            enabled = true
          }
          file = {
            enabled = true
          }
        }
        "keySource" : "Microsoft.Keyvault",
        keyvaultproperties = {
          keyname     = "${var.storage_key_name}"
          keyvaulturi = "${var.keyvault_uri}"
          keyversion  = ""
        }
      }
    }
  })
}


resource "time_sleep" "wait_60_seconds" {
  depends_on       = [azurerm_recovery_services_vault.vault]
  create_duration  = "60s"
  destroy_duration = "30s"
}

resource "azurerm_site_recovery_fabric" "fabric_primary" {
  depends_on          = [azurerm_recovery_services_vault.vault, time_sleep.wait_60_seconds]
  count               = var.create_asr ? 1 : 0
  name                = "asr-a2a-default-${module.region.location_short}"
  resource_group_name = azurerm_resource_group.recovery.name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name
  location            = module.region.location
}

resource "azurerm_site_recovery_fabric" "fabric_secondary" {
  depends_on          = [azurerm_recovery_services_vault.vault, time_sleep.wait_60_seconds]
  count               = var.create_asr ? 1 : 0
  name                = "asr-a2a-default-${module.region.paired_location.location_short}"
  resource_group_name = azurerm_resource_group.recovery.name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name
  location            = module.region.paired_location.location
}

resource "azurerm_site_recovery_protection_container" "pc_primary" {
  count                = var.create_asr ? 1 : 0
  name                 = "asr-pc-${module.region.location_short}"
  resource_group_name  = azurerm_resource_group.recovery.name
  recovery_vault_name  = azurerm_recovery_services_vault.vault.name
  recovery_fabric_name = azurerm_site_recovery_fabric.fabric_primary[0].name
}

resource "azurerm_site_recovery_protection_container" "pc_secondary" {
  count                = var.create_asr ? 1 : 0
  name                 = "asr-pc-${module.region.paired_location.location_short}"
  resource_group_name  = azurerm_resource_group.recovery.name
  recovery_vault_name  = azurerm_recovery_services_vault.vault.name
  recovery_fabric_name = azurerm_site_recovery_fabric.fabric_secondary[0].name
}

resource "azurerm_site_recovery_replication_policy" "policy" {
  count                                                = var.create_asr ? 1 : 0
  name                                                 = "replication_policy"
  resource_group_name                                  = azurerm_resource_group.recovery.name
  recovery_vault_name                                  = azurerm_recovery_services_vault.vault.name
  recovery_point_retention_in_minutes                  = var.recovery_point_retention_in_minutes
  application_consistent_snapshot_frequency_in_minutes = var.application_consistent_snapshot_frequency_in_minutes
}



resource "azurerm_backup_policy_vm" "backup_policies" {
  for_each            = var.create_backup ? var.backup_policies_vm : {}
  name                = each.key
  resource_group_name = azurerm_resource_group.recovery.name
  recovery_vault_name = azurerm_recovery_services_vault.vault.name

  timezone                       = each.value.timezone
  policy_type                    = each.value.policy_type
  instant_restore_retention_days = each.value.instant_restore_retention_days == 0 ? null : each.value.instant_restore_retention_days


  backup {
    frequency     = each.value.backup_frequency
    time          = each.value.backup_time
    hour_interval = each.value.backup_frequency == "Daily" ? each.value.backup_hour_interval : null
    hour_duration = each.value.backup_frequency == "Daily" ? each.value.backup_hour_duration : null
    weekdays      = each.value.backup_frequency == "Weekly" ? each.value.retention.weekdays : null
  }

  dynamic "retention_daily" {
    for_each = each.value.backup_frequency == "Daily" || each.value.retention.daily_backups_retention != null ? [""] : []
    content {
      count = each.value.retention.daily_backups_retention
    }
  }

  dynamic "retention_weekly" {
    for_each = each.value.backup_frequency == "Weekly" || each.value.retention.weekly_backups_retention != null ? [""] : []
    content {
      count    = each.value.retention.weekly_backups_retention
      weekdays = each.value.retention.weekdays
    }
  }

  dynamic "retention_monthly" {
    for_each = each.value.retention.monthly_backups_retention != null ? [""] : []
    content {
      count             = each.value.retention.monthly_backups_retention
      weekdays          = each.value.retention.months_weekdays
      weeks             = each.value.retention.months_weeks
      days              = each.value.retention.months_days
      include_last_days = each.value.retention.include_last_days
    }
  }

  dynamic "retention_yearly" {
    for_each = each.value.retention.yearly_backups_retention != null ? [""] : []
    content {
      count             = each.value.retention.yearly_backups_retention
      months            = each.value.retention.yearly_months
      weekdays          = each.value.retention.yearly_weekdays
      weeks             = each.value.retention.yearly_weeks
      days              = each.value.retention.yearly_days
      include_last_days = each.value.retention.include_last_days
    }
  }
}

resource "azurerm_private_endpoint" "vault-pep-backup" {
  count               = var.create_peps && var.create_backup ? 1 : 0
  name                = "${module.naming.recovery_services_vault.name}-backup-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.recovery.name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "${module.naming.recovery_services_vault.name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_recovery_services_vault.vault.id
    subresource_names              = ["AzureBackup"]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [for k, v in var.dns_zones : v if contains(["privatelink.${module.region.location_short}.backup.windowsazure.com", "privatelink.queue.core.windows.net", "privatelink.blob.core.windows.net", "storage.azure.net"], k)]
  }
}

resource "azurerm_private_endpoint" "vault-pep-asr" {
  count               = var.create_peps && var.create_asr ? 1 : 0
  name                = "${module.naming.recovery_services_vault.name}-asr-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.recovery.name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "${module.naming.recovery_services_vault.name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_recovery_services_vault.vault.id
    subresource_names              = ["AzureSiteRecovery"]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [for k, v in var.dns_zones : v if contains(["privatelink.siterecovery.windowsazure.com"], k)]
  }
}
