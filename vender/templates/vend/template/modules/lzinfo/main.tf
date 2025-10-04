data "azurerm_resources" "networks" {
  type = "Microsoft.Network/virtualNetworks"
}

data "azurerm_resources" "routetables" {
  type = "Microsoft.Network/routeTables"
}

data "azurerm_resources" "nsgs" {
  type = "Microsoft.Network/networkSecurityGroups"
}

data "azurerm_resources" "keyvaults" {
  type = "Microsoft.KeyVault/vaults"
}

data "azurerm_resources" "storageaccounts" {
  type = "Microsoft.Storage/storageAccounts"
}

data "azurerm_resources" "des" {
  type = "Microsoft.Compute/diskEncryptionSets"
}

data "azurerm_route_table" "routetable" {
  name                = [for x in data.azurerm_resources.routetables.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "network-route")][0]
  resource_group_name = [for x in data.azurerm_resources.routetables.resources : x.resource_group_name if x.location == module.region.location_cli && endswith(x.name, "network-route")][0]
}

data "azurerm_virtual_network" "vnet" {
  name                = [for x in data.azurerm_resources.networks.resources : x.name if x.location == module.region.location_cli][0]
  resource_group_name = [for x in data.azurerm_resources.networks.resources : x.resource_group_name if x.location == module.region.location_cli][0]
}

data "azurerm_key_vault" "keyvault" {
  name                = [for x in data.azurerm_resources.keyvaults.resources : x.name if x.location == module.region.location_cli][0]
  resource_group_name = [for x in data.azurerm_resources.keyvaults.resources : x.resource_group_name if x.location == module.region.location_cli && endswith(x.resource_group_name, "-core-rg")][0]
}

data "azurerm_disk_encryption_set" "des" {
  name                = [for x in data.azurerm_resources.des.resources : x.name if x.location == module.region.location_cli][0]
  resource_group_name = [for x in data.azurerm_resources.des.resources : x.resource_group_name if x.location == module.region.location_cli && endswith(x.resource_group_name, "-core-rg")][0]
}

data "azurerm_key_vault_secret" "joinusr" {
  name         = "ad-join-usr"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_key_vault_secret" "joinpwd" {
  name         = "ad-join-pwd"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_key_vault_secret" "lawkey" {
  name         = "law-secret"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_key_vault_secret" "lawid" {
  name         = "law-id"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_key_vault_secret" "lawname" {
  name         = "law-name"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_storage_account" "cicdstorage_local" {
  count               = length([for x in data.azurerm_resources.storageaccounts.resources : x.name if x.location == module.region.location_cli && endswith(x.resource_group_name, "-cicd-rg")]) > 0 ? 1 : 0
  name                = [for x in data.azurerm_resources.storageaccounts.resources : x.name if x.location == module.region.location_cli && endswith(x.resource_group_name, "-cicd-rg")][0]
  resource_group_name = [for x in data.azurerm_resources.storageaccounts.resources : x.resource_group_name if x.location == module.region.location_cli && endswith(x.resource_group_name, "-cicd-rg")][0]
}

data "azurerm_storage_account" "cicdstorage_remote" {
  count               = length([for x in data.azurerm_resources.storageaccounts.resources : x.name if x.location == module.region.paired_location.location_cli && endswith(x.resource_group_name, "-cicd-rg")]) > 0 ? 1 : 0
  name                = [for x in data.azurerm_resources.storageaccounts.resources : x.name if x.location == module.region.paired_location.location_cli && endswith(x.resource_group_name, "-cicd-rg")][0]
  resource_group_name = [for x in data.azurerm_resources.storageaccounts.resources : x.resource_group_name if x.location == module.region.paired_location.location_cli && endswith(x.resource_group_name, "-cicd-rg")][0]
}

data "azurerm_subnet" "subnets" {
  for_each             = toset(data.azurerm_virtual_network.vnet.subnets)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_virtual_network.vnet.resource_group_name
}

data "azurerm_network_security_group" "nsg" {
  name                = [for x in data.azurerm_resources.nsgs.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "network-nsg")][0]
  resource_group_name = [for x in data.azurerm_resources.nsgs.resources : x.resource_group_name if x.location == module.region.location_cli][0]
}

data "azapi_resource_list" "dnszones" {
  type                   = "Microsoft.Network/privateDnsZones@2020-06-01"
  parent_id              = "/subscriptions/8c87f60e-0584-44fe-83b6-21e74f64b5ad/resourceGroups/fbd-p-gbl-elz-conn-dns-rg"
  response_export_values = ["*"]
}
