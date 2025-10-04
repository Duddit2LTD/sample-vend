resource "azurerm_storage_account" "tf_sto_states" {
  # checkov:skip=CKV_AZURE_33: Storage account won't have queues, and this triggers a key error attempting to set logging policy via AzureRM
  # checkov:skip=CKV2_AZURE_1: CMK is done via AZAPI
  # checkov:skip=CKV2_AZURE_33: Storage account gets pep later    
  # checkov:skip=CKV_AZURE_35: We require a bootstrap option, the 2nd application locks down the storage account.
  # checkov:skip=CKV2_AZURE_40: Unfortunately ACR tasks need SAS keys so key based auth is required.
  # checkov:skip=CKV2_AZURE_41: We also want a long lived SAS key
  # checkov:skip=CKV_AZURE_59: For custom script extensions to work, azure platform requires access so restricted public access is needed.
  # checkov:skip=CKV_AZURE_244: False positive
  count                             = var.paired_storage_account == false ? 1 : 0
  name                              = strcontains(var.name_prefix, "cicd") ? replace(module.naming_cicd.storage_account.name_unique, "-", "") : replace(substr(sha256("${module.naming_cicd.storage_account.name_unique}"),0,23) , "-", "")
  resource_group_name               = var.resource_group_name
  location                          = module.region.location
  account_tier                      = "Standard"
  account_kind                      = "StorageV2"
  account_replication_type          = length(data.azurerm_location.location.zone_mappings)>1 ? "GZRS" : "GRS"
  public_network_access_enabled     = var.BOOTSTRAP || var.enable_acr_access
  https_traffic_only_enabled        = true
  cross_tenant_replication_enabled  = false
  infrastructure_encryption_enabled = true
  shared_access_key_enabled         = var.enable_acr_access
  min_tls_version                   = "TLS1_2"
  network_rules {
    default_action = var.BOOTSTRAP ? "Allow" : "Deny"
    bypass         = ["AzureServices"]
  }
  blob_properties {
    versioning_enabled                = true
    change_feed_enabled               = true
    change_feed_retention_in_days     = 14
    restore_policy {
      days = 14
    }
    delete_retention_policy {
      days = 15
    }
    container_delete_retention_policy {
      days = 15
    }
  }
  /*queue_properties {
    logging {
      delete                = true
      read                  = true
      write                 = true
      version               = "1.0"
      retention_policy_days = 1
    }
  }*/
  allow_nested_items_to_be_public = false
  identity {
    type = "SystemAssigned"
  }
  tags = merge(
    var.tags,
    {
      "description" = "Storage Account that holds the Terraform state files.",
      "component"   = "${var.name_prefix}"
  })

  lifecycle {
    ignore_changes = [
      customer_managed_key, account_replication_type
    ]
  }
}

resource "azurerm_role_assignment" "tf_storage_keyvault_rbac" {
  count                = var.paired_storage_account == false ? 1 : 0
  scope                = "${var.keyvault_id}/keys/${var.storage_key_name}"
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_storage_account.tf_sto_states[0].identity[0].principal_id
}

resource "azapi_resource_action" "cmk_storageaccount" {
  count       = var.paired_storage_account == false ? 1 : 0
  type        = "Microsoft.Storage/storageAccounts@2021-09-01"
  resource_id = azurerm_storage_account.tf_sto_states[0].id
  method      = "PATCH"
  depends_on = [
    azurerm_storage_account.tf_sto_states,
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

locals {
  storageid   = var.paired_storage_account == false ? azurerm_storage_account.tf_sto_states[0].id : var.paired_storage_account_id
  storagename = var.paired_storage_account == false ? azurerm_storage_account.tf_sto_states[0].name : var.paired_storage_account_name
}

resource "azurerm_private_endpoint" "tf_pep_sto_states" {
  count = var.paired_storage_account == false ? 1 : 0
  name                = "${local.storagename}-pep"
  resource_group_name = var.resource_group_name
  location            = module.region.location
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "psc-${local.storagename}"
    is_manual_connection           = false
    private_connection_resource_id = local.storageid
    subresource_names              = ["blob"] 
  }

  private_dns_zone_group {
    name                 = "blob" 
    private_dns_zone_ids = [lookup(var.private_dns_zones, "privatelink.blob.core.windows.net")]
  }
  tags = merge(
    var.tags,
    {
      "description" = "Private endpoint for storage account utilised for Terraform state files.",
      "component"   = "${var.name_prefix}"
  })  
}

// RBAC for CICD agent
resource "azurerm_role_assignment" "tf_umi_sto_rbac" {
  count                = var.paired_storage_account == false ? 1 : 0
  scope                = azurerm_storage_account.tf_sto_states[0].id
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
  lifecycle {
    ignore_changes = [ principal_id ]
  }
}

resource "azurerm_role_assignment" "tf_umi_sto_rbac_paired" {
  count                = var.paired_storage_account ? 1 : 0
  provider             = azurerm.paired_subscription
  scope                = local.storageid
  role_definition_name = "Storage Blob Data Owner"
  principal_id         = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id
  lifecycle {
    ignore_changes = [ principal_id ]
  }
}

// RBAC for current TF session to upload
resource "azurerm_role_assignment" "tf_sto_rbac" {
  count                = var.paired_storage_account == false ? 1 : 0
  scope                = azurerm_storage_account.tf_sto_states[0].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azuread_client_config.current.object_id
  lifecycle {
    ignore_changes = [ principal_id ]
  }
}
