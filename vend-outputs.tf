output "elz-data" {
  sensitive = true
  value = local.core_data
}

output "STATE_LOCATION" {
  value = var.no_resources ? "" : module.subscription_resources[0].storage_account_location
}

output "STATE_RESOURCEGROUP" {
  value = var.no_resources ? "" : module.subscription_resources[0].storage_account_resource_group
}

output "STATE_STORAGEACCOUNT" {
  value = var.no_resources ? "" : module.subscription_resources[0].storage_account_name
}

output "STATE_STORAGECONTAINER" {
  value = "${local.workload}"
}