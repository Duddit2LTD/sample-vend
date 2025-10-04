data "azurerm_resources" "dnszones" {
  provider = azurerm.dns
  type = "Microsoft.Network/privateDnsZones"
  resource_group_name = var.private_dns_zone_resource_group
}

