module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

data "azurerm_location" "location" {
  location = module.region.location
}

module "naming_diag" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix), "diag"])
}

resource "azurerm_storage_account" "diagstorage" {
  # checkov:skip=CKV_AZURE_206: Not required for flow logs storage
  # checkov:skip=CKV2_AZURE_1: User has the option to setup CMK, but its patched onto the resource
  # checkov:skip=CKV2_AZURE_33: Storage account gets pep later    
  # checkov:skip=CKV2_AZURE_38: We don't need soft delete on a diagnostic storage account
  # checkov:skip=CKV_AZURE_244: False positive
  # checkov:skip=CKV_AZURE_33: Not possible without data plane
  name                              = replace(module.naming_diag.storage_account.name_unique,"-","")
  resource_group_name               = var.resource_group_name
  location                          = var.location
  account_kind                      = "StorageV2"
  account_tier                      = "Standard"
  account_replication_type          = length(data.azurerm_location.location.zone_mappings)>1 ? "GZRS" : "GRS"
  access_tier                       = "Hot"
  https_traffic_only_enabled        = true
  default_to_oauth_authentication   = true
  min_tls_version                   = "TLS1_2"
  public_network_access_enabled     = false
  allow_nested_items_to_be_public   = false
  is_hns_enabled                    = false
  nfsv3_enabled                     = false
  infrastructure_encryption_enabled = true
  sftp_enabled                      = false
  shared_access_key_enabled         = false
  # queue_properties {
  #   logging {
  #     delete                = true
  #     read                  = true
  #     write                 = true
  #     version               = "1.0"
  #     retention_policy_days = 10
  #   }
  #   hour_metrics {
  #     enabled               = true
  #     include_apis          = true
  #     version               = "1.0"
  #     retention_policy_days = 10
  #   }
  #   minute_metrics {
  #     enabled               = true
  #     include_apis          = true
  #     version               = "1.0"
  #     retention_policy_days = 10
  #   }
  # }
  identity {
    type = "SystemAssigned"
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices", "Logging", "Metrics"]
  }
  tags = merge(var.tags,
    {
      "description" = "Diagnostic storage for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
  lifecycle {
    ignore_changes = [customer_managed_key]
  }
}

resource "azurerm_role_assignment" "storage_keyvault_rbac" {
  count                = var.keyvault_enabled ? 1 : 0
  scope                = "${var.keyvault_id}/keys/${var.storage_key_name}"
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_storage_account.diagstorage.identity[0].principal_id
}

/* Doesn't work without data plane access
resource "azurerm_storage_account_customer_managed_key" "storage_cmk" {
  depends_on         = [azurerm_role_assignment.storage_keyvault_rbac]
  count              = var.keyvault_enabled ? 1 : 0
  storage_account_id = azurerm_storage_account.diagstorage.id
  key_vault_id       = var.keyvault_id
  key_name           = var.storage_key_name
}
*/

resource "azapi_resource_action" "cmk_storageaccount" {
  type        = "Microsoft.Storage/storageAccounts@2021-09-01"
  count       = var.keyvault_enabled ? 1 : 0
  resource_id = azurerm_storage_account.diagstorage.id
  method      = "PATCH"
  depends_on = [
    azurerm_storage_account.diagstorage,
    azurerm_role_assignment.storage_keyvault_rbac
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
        requireInfrastructureEncryption = true
      }
    }
  })
}


resource "azapi_update_resource" "defender_settings" {
  name      = "current"
  type      = "Microsoft.Security/DefenderForStorageSettings@2022-12-01-preview"
  parent_id = azurerm_storage_account.diagstorage.id
  body = jsonencode({
    properties = {
      isEnabled = false
      malwareScanning = {
        onUpload = {
          isEnabled     = false
          capGBPerMonth = -1
        }
      }
      sensitiveDataDiscovery = {
        isEnabled = false
      }
      overrideSubscriptionLevelSettings = true
    }
  })
}
