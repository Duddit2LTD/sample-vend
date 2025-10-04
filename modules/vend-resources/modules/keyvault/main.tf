## Get the configuration of the AzureRM provider
data "azurerm_client_config" "current" {}
 
resource "time_offset" "expiration_days" {
  offset_days = 90
}
 
locals {
  contacts = (var.contact_name != null && var.contact_email != null && var.contact_phone != null) ? ["contact"] : []
}
 
module "region" {
  # checkov:skip=CKV_TF_1: No Module Hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}
 
module "naming_keyvault" {
  # checkov:skip=CKV_TF_1: No Module Hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix)])
}
 
resource "azurerm_key_vault" "keyvault" {
  # checkov:skip=CKV_AZURE_189: This will flag during a bootstrap, but is correcly secured later.
  # checkov:skip=CKV2_AZURE_32: Keyvault gets pep later  
  name                            = module.naming_keyvault.key_vault.name_unique
  location                        = var.location
  resource_group_name             = var.resource_group_name
  tenant_id                       = data.azurerm_client_config.current.tenant_id
  enabled_for_disk_encryption     = true
  enabled_for_template_deployment = true
  enable_rbac_authorization       = true
  enabled_for_deployment          = true
  soft_delete_retention_days      = 7
  purge_protection_enabled        = true
  public_network_access_enabled   = var.BOOTSTRAP ? true : false
  sku_name                        = var.sku
  network_acls {
    default_action = var.BOOTSTRAP ? "Allow" : "Deny"
    bypass         = "AzureServices"
  }
  dynamic "contact" {
    for_each = var.contact_name != null && var.contact_email != null && var.contact_phone != null ? range(1) : range(0)
    iterator = v
    content {
      name  = var.contact_name
      email = var.contact_email
      phone = var.contact_phone
    }
  }
  tags = merge(var.tags,
    {
      "description" = "Keyvault for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
}
 
// Assign the permissions required to support terraform managing the keyvault
resource "azurerm_role_assignment" "keyvault_rbac" {
  scope                = azurerm_key_vault.keyvault.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}
 
// We use azapi to create the keys because it uses the control plane, not the data plane, and TF typically cannot reach a private keyvault,
// or has issues when the pep is added in the same session
 
resource "azapi_resource_action" "keyvault_storage_key" {
  type        = "Microsoft.KeyVault/vaults/keys@2022-07-01"
  resource_id = "${azurerm_key_vault.keyvault.id}/keys/cmk-storage"
  method      = "PUT"
  body = jsonencode({
    properties = {
      attributes = {
        enabled    = true
        exp        = time_offset.expiration_days.unix
        exportable = false
        nbf        = 0
      }
      curveName = "P-384"
      keyOps = [
        "decrypt",
        "encrypt",
        "sign",
        "unwrapKey",
        "verify",
        "wrapKey"
      ]
      keySize = 2048
      kty     = lower(var.sku) == "standard" ? "RSA" : "RSA-HSM"
      rotationPolicy = {
        lifetimeActions = [
          {
            action = {
              type = "Rotate"
            }
            trigger = {
              timeAfterCreate  = "P53D"
              timeBeforeExpiry = null
            }
          },
          {
            action = {
              type = "Notify"
            }
            trigger = {
              timeAfterCreate  = null
              timeBeforeExpiry = "P7D"
            }
          }
        ],
        attributes = {
          expiryTime = "P60D"
        }
      }
    }
  })
}
 
resource "azapi_resource_action" "keyvault_compute_key" {
  type        = "Microsoft.KeyVault/vaults/keys@2022-07-01"
  resource_id = "${azurerm_key_vault.keyvault.id}/keys/cmk-compute"
  method      = "PUT"
  body = jsonencode({
    properties = {
      attributes = {
        enabled    = true
        exp        = time_offset.expiration_days.unix
        exportable = false
        nbf        = 0
      }
      curveName = "P-384"
      keyOps = [
        "decrypt",
        "encrypt",
        "sign",
        "unwrapKey",
        "verify",
        "wrapKey"
      ]
      keySize = 2048
      kty     = lower(var.sku) == "standard" ? "RSA" : "RSA-HSM"
      rotationPolicy = {
        lifetimeActions = [
          {
            action = {
              type = "Rotate"
            }
            trigger = {
              timeAfterCreate  = "P53D"
              timeBeforeExpiry = null
            }
          },
          {
            action = {
              type = "Notify"
            }
            trigger = {
              timeAfterCreate  = null
              timeBeforeExpiry = "P7D"
            }
          }
        ],
        attributes = {
          expiryTime = "P60D"
        }
      }
    }
  })
}
 
# resource "azurerm_disk_encryption_set" "des" {
#   count                     = var.deploy_des ? 1 : 0
#   name                      = module.naming_keyvault.disk_encryption_set.name
#   resource_group_name       = var.resource_group_name
#   location                  = var.location
#   key_vault_key_id          = "${azurerm_key_vault.keyvault.vault_uri}keys/cmk-compute"
#   encryption_type           = "EncryptionAtRestWithPlatformAndCustomerKeys"
#   auto_key_rotation_enabled = true
#   identity {
#     type = "SystemAssigned"
#   }
#   tags = merge(var.tags,
#     {
#       "description" = "Disk Encryption Set for ${var.name_prefix}",
#       "component"   = "${var.name_prefix}"
#   })
# }
 
# // Assign the permissions required to support the disk encryption set reaching the keyvault key for cmk
# resource "azurerm_role_assignment" "des_keyvault_rbac" {
#   count                = var.deploy_des ? 1 : 0
#   scope                = azurerm_key_vault.keyvault.id
#   role_definition_name = "Key Vault Crypto Service Encryption User"
#   principal_id         = azurerm_disk_encryption_set.des[0].identity[0].principal_id
# }
 
resource "azapi_resource_action" "keyvault_backup_key" {
  count       = var.rsv_enabled ? 1 : 0
  type        = "Microsoft.KeyVault/vaults/keys@2022-07-01"
  resource_id = "${azurerm_key_vault.keyvault.id}/keys/cmk-recovery"
  method      = "PUT"
  body = jsonencode({
    properties = {
      attributes = {
        enabled    = true
        exp        = time_offset.expiration_days.unix
        exportable = false
        nbf        = 0
      }
      curveName = "P-384"
      keyOps = [
        "decrypt",
        "encrypt",
        "sign",
        "unwrapKey",
        "verify",
        "wrapKey"
      ]
      keySize = 2048
      kty     = lower(var.sku) == "standard" ? "RSA" : "RSA-HSM"
      rotationPolicy = {
        lifetimeActions = [
          {
            action = {
              type = "Rotate"
            }
            trigger = {
              timeAfterCreate  = "P53D"
              timeBeforeExpiry = null
            }
          },
          {
            action = {
              type = "Notify"
            }
            trigger = {
              timeAfterCreate  = null
              timeBeforeExpiry = "P7D"
            }
          }
        ],
        attributes = {
          expiryTime = "P60D"
        }
      }
    }
  })
}
 
data "azapi_resource" "recovery_key_version" {
  count                  = var.rsv_enabled ? 1 : 0
  type                   = "Microsoft.KeyVault/vaults/keys/versions@2022-07-01"
  name                   = "/"
  parent_id              = "${azurerm_key_vault.keyvault.id}/keys/cmk-recovery"
  response_export_values = ["*"]
  depends_on = [
    azapi_resource_action.keyvault_compute_key
  ]
}