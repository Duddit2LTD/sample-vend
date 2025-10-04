output "spoke_resource_group_id" {
  value = azurerm_resource_group.networkrg.id
}
output "spoke_resource_group_name" {
  value = azurerm_resource_group.networkrg.name
}
output "spoke_vnet_name" {
  value = azurerm_virtual_network.vnetspoke.name
}
output "spoke_vnet_id" {
  value = azurerm_virtual_network.vnetspoke.id
}
output "spoke_plink_subnet_name" {
  value = try(azurerm_subnet.plink_subnet[0].name,"")
}
output "spoke_plink_subnet_id" {
  value = try(azurerm_subnet.plink_subnet[0].id,"")
}
output "spoke_network_security_group_id" {
  value = azurerm_network_security_group.nsg.id
}
output "spoke_network_security_group_name" {
  value = azurerm_network_security_group.nsg.name
}
output "spoke_route_table_id" {
  value = azurerm_route_table.rt.id
}
output "spoke_route_table_name" {
  value = azurerm_route_table.rt.name
}
output "spoke_asgs" {
  value = { for x in azurerm_application_security_group.tf_asg_set : x.name => x.id } 
}
