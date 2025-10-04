output "vmss_id" {
  value = var.ostype == "Linux" ? azurerm_linux_virtual_machine_scale_set.tf_cicdpool_linux[0].id : azurerm_windows_virtual_machine_scale_set.tf_cicdpool_win[0].id
}

output "setup_blobs" {
  value = concat([for blob in azurerm_storage_blob.module_blobs : blob.url], [for blob in azurerm_storage_blob.deployment_blobs : blob.url])
}