output "vnet" {
  value = data.azurerm_virtual_network.vnet
  description = "The virtual network resource for the landing zone in this region"
}

output "route" {
  value = data.azurerm_route_table.routetable
  description = "The default routing table for the virtual network in this region"
}

output "nsg" {
  value = data.azurerm_network_security_group.nsg
  description = "The primary nsg for the virtual network in this region"
}

output "nva" {
   value = [for x in data.azurerm_route_table.routetable.route : x.next_hop_in_ip_address if x.name == "Default"][0]
  description = "The IP of the central nva in this region"
}

output "keyvault" {
  value = data.azurerm_key_vault.keyvault
  description = "The primary cicd keyvault in this region"  
}

output "subnets" {
  value = data.azurerm_subnet.subnets
  description = "The subnets presently created within the vnet in this region"  
}

output "cicdstorage" {
  value = length(data.azurerm_storage_account.cicdstorage_local)>0 ? data.azurerm_storage_account.cicdstorage_local[0] : data.azurerm_storage_account.cicdstorage_remote[0]
  description = "The cicd storage account for this region pair (used for scripts and storage)"  
}

output "des" {
  value = data.azurerm_disk_encryption_set.des
  description = "The disk encryption set to use for this region"  
}

output "zone_mappings" {
  value = data.azurerm_location.region.zone_mappings
  description = "The zone mappings for this azure region"  
}

output "cmk_keyname" {
  value = "cmk-storage"
  description = "The default key name for customer managed keys for storage accounts"
}

output "dnszones" {
  value = { for x in data.azapi_resource_list.dnszones.output.value : x.name => x.id }
  description = "The global private DNS zones list"
}

output "adjoinuser" {
  value = data.azurerm_key_vault_secret.joinusr.value
  sensitive = true
  description = "The AD join username secret"  
}

output "adjoinpwd" {
  value = data.azurerm_key_vault_secret.joinpwd.value
  sensitive = true
  description = "The AD join password secret"  
}

output "log_analytics_wsid" {
  value = data.azurerm_key_vault_secret.lawid.value
  sensitive = true
  description = "The LAW id to leverage in this region"  
}

output "log_analytics_wsname" {
  value = data.azurerm_key_vault_secret.lawname.value
  sensitive = true
  description = "The LAW name to leverage in this region"  
}

output "log_analytics_wskey" {
  value = data.azurerm_key_vault_secret.lawkey.value
  sensitive = true
  description = "The LAW key to leverage in this region"  
}
