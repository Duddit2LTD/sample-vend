output "umi_id" {
 value = azurerm_user_assigned_identity.tf_cicdpool_uami.id  
}
output "umi_client_id" {
 value = azurerm_user_assigned_identity.tf_cicdpool_uami.client_id   
}
output "umi_client_principal_id" {
 value = azurerm_user_assigned_identity.tf_cicdpool_uami.principal_id   
}
output "storage_account_id" {
  value = local.storageid
}
output "storage_account_name" {
  value = local.storagename
}
output "storage_primary_connection_string" {
  value = try(azurerm_storage_account.tf_sto_states[0].primary_blob_connection_string, null)
}