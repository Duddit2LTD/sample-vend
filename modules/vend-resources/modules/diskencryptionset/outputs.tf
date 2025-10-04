# output "keyvault_rg" {
#   value = var.resource_group_name
# }

# output "keyvault_name" {
#   value = azurerm_key_vault.keyvault.name
# }

# output "keyvault_id" {
#   value = azurerm_key_vault.keyvault.id
# }

# output "keyvault_uri" {
#   value = azurerm_key_vault.keyvault.vault_uri
# }

output "des_id" {
  value = azurerm_disk_encryption_set.des.id
}

# output "storage_key_name" {
#   value = "cmk-storage"
# }

# output "rsv_key_uri" {
#   value = try(jsondecode(data.azapi_resource.recovery_key_version[0].output).value[0].properties.keyUriWithVersion, null)
# }

# output "rsv_key_id" {
#   value = "${azurerm_key_vault.keyvault.id}/keys/cmk-recovery"
# }
