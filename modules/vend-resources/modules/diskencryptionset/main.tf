## Get the configuration of the AzureRM provider
data "azurerm_client_config" "current" {}

module "region" {
  # checkov:skip=CKV_TF_1: No Module Hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}
 
module "naming_des" {
  # checkov:skip=CKV_TF_1: No Module Hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix)])
}
 
resource "azurerm_disk_encryption_set" "des" {
  name                      = module.naming_des.disk_encryption_set.name
  resource_group_name       = var.resource_group_name
  location                  = var.location
  key_vault_key_id          = "${var.vault_uri}keys/cmk-compute"
  encryption_type           = "EncryptionAtRestWithPlatformAndCustomerKeys"
  auto_key_rotation_enabled = true
  identity {
    type = "SystemAssigned"
  }
  tags = merge(var.tags,
    {
      "description" = "Disk Encryption Set for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
  lifecycle {
    ignore_changes = [ encryption_type ]
  }
}
 
// Assign the permissions required to support the disk encryption set reaching the keyvault key for cmk
resource "azurerm_role_assignment" "des_keyvault_rbac" {
  scope                = var.keyvault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_disk_encryption_set.des.identity[0].principal_id
}
 