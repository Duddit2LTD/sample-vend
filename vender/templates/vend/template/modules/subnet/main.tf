
resource "azurerm_subnet" "subnet" {
  for_each             = local.subnets
  name                 = "sn-${each.key}"
  resource_group_name  = local.virtual_network_rg
  virtual_network_name = local.virtual_network_name
  address_prefixes     = [each.value]
}

resource "azurerm_route_table" "routetable" {
  count               = length(var.cidrs) > 0 && length(var.tiers) > 0 ? 1 : 0
  name                = local.app_rt_name
  location            = module.region.location
  resource_group_name = local.default_route_rg
  lifecycle {
    ignore_changes = [tags]
  }
}

# Push default routes via FW
resource "azurerm_route" "DefaultviaFW" {
  count                   = length(var.cidrs) > 0 && length(var.tiers) > 0 ? 1 : 0
  name                   = "Default"
  resource_group_name    = azurerm_route_table.routetable[0].resource_group_name
  route_table_name       = azurerm_route_table.routetable[0].name
  address_prefix         = "0.0.0.0/0"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = local.firewall_ip
}

# Override the local vnet routing for the new route table to push traffic via the FW by default
resource "azurerm_route" "newrtsubnetsviaFW" {
  for_each               = length(azurerm_route_table.routetable) == 0 ? {} : { for i, v in data.azurerm_subnet.subnets : i => v.address_prefix if i != "sn-privatelink" && contains(var.cidrs, v.address_prefix) == false }
  name                   = "${each.key}-via-Firewall"
  resource_group_name    = azurerm_route_table.routetable[0].resource_group_name
  route_table_name       = azurerm_route_table.routetable[0].name
  address_prefix         = each.value
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = local.firewall_ip
}

# Override the local vnet routing in all route tables to push traffic via the FW by default
resource "azurerm_route" "subnetsviaFW" {
  depends_on             = [azurerm_route_table.routetable]
  for_each               = local.inject_route_tables
  name                   = "sn-${each.value.name}-via-Firewall"
  resource_group_name    = each.value.rt_rg
  route_table_name       = each.value.rt_name
  address_prefix         = each.value.subnet
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = local.firewall_ip
}

# Associate the correct route table with the subnet
resource "azurerm_subnet_route_table_association" "rtassociation" {
  for_each       = azurerm_subnet.subnet
  subnet_id      = azurerm_subnet.subnet[each.key].id
  route_table_id = length(azurerm_route_table.routetable) > 0 ? azurerm_route_table.routetable[0].id : local.default_route_id
}

# Ensure the NSG is associated with the subnet
resource "azurerm_subnet_network_security_group_association" "nsgassociation" {
  for_each                  = azurerm_subnet.subnet
  subnet_id                 = azurerm_subnet.subnet[each.key].id
  network_security_group_id = local.default_nsg_id
}

resource "azurerm_network_security_rule" "testing_nsg_rules_in" {
  for_each                                   = var.test_mode ? tomap(local.inbound_rules) : tomap({})
  network_security_group_name                = local.default_nsg_name
  resource_group_name                        = local.default_nsg_rg
  name                                       = each.key
  priority                                   = coalesce(var.nsg_ordinal, local.nsg_ordinal) + index(keys(local.inbound_rules), each.key)
  access                                     = each.value.access
  direction                                  = "Inbound"

  protocol                                   = each.value.protocol
  source_address_prefix                      = each.value.sourceAddressPrefix
  source_address_prefixes                    = each.value.sourceAddressPrefixes
  source_application_security_group_ids      = each.value.sourceApplicationSecurityGroups
  source_port_range                          = each.value.sourcePortRange

  destination_address_prefix =                 each.value.destinationAddressPrefix
  destination_address_prefixes               = each.value.destinationAddressPrefixes!=null ? each.value.destinationAddressPrefixes : each.value.destinationAddressPrefix==null && each.value.destinationApplicationSecurityGroups==null ? [for i, v in local.subnets : v] : null
  destination_application_security_group_ids = each.value.destinationApplicationSecurityGroups
  destination_port_range                     = each.value.destinationPortRange
}

resource "azurerm_network_security_rule" "testing_nsg_rule_block_in" {
  count                        = var.test_mode ? 1 : 0
  network_security_group_name  = local.default_nsg_name
  resource_group_name          = local.default_nsg_rg
  name                         = "${var.application}-test-block-access-in"
  priority                     = coalesce(var.nsg_ordinal, local.nsg_ordinal) + 99
  source_port_range            = "*"
  destination_port_range       = "*"
  protocol                     = "*"
  source_address_prefix        = "*"
  destination_address_prefixes = [for i, v in local.subnets : v]
  access                       = "Deny"
  direction                    = "Inbound"
}

resource "azurerm_network_security_rule" "testing_nsg_rules_out" {
  for_each                                   = var.test_mode ? tomap(local.outbound_rules) : tomap({})
  network_security_group_name                = local.default_nsg_name
  resource_group_name                        = local.default_nsg_rg
  name                                       = each.key
  priority                                   = coalesce(var.nsg_ordinal, local.nsg_ordinal) + index(keys(local.outbound_rules), each.key)
  access                                     = each.value.access
  direction                                  = "Outbound"

  protocol                                   = each.value.protocol
  source_address_prefix                      = each.value.sourceAddressPrefix
  source_address_prefixes                    = each.value.sourceAddressPrefixes !=null ? each.value.sourceAddressPrefixes : each.value.sourceAddressPrefix==null && each.value.sourceApplicationSecurityGroups==null ? [for i, v in local.subnets : v] : null
  source_application_security_group_ids      = each.value.sourceApplicationSecurityGroups
  source_port_range                          = each.value.sourcePortRange

  destination_address_prefix =                 each.value.destinationAddressPrefix
  destination_address_prefixes               = each.value.destinationAddressPrefixes
  destination_application_security_group_ids = each.value.destinationApplicationSecurityGroups
  destination_port_range                     = each.value.destinationPortRange
}

resource "azurerm_network_security_rule" "testing_nsg_rule_block_out" {
  count                       = var.test_mode ? 1 : 0
  network_security_group_name = local.default_nsg_name
  resource_group_name         = local.default_nsg_rg
  name                        = "${var.application}-test-block-access-out"
  priority                    = coalesce(var.nsg_ordinal, local.nsg_ordinal) + 99
  source_port_range           = "*"
  destination_port_range      = "*"
  protocol                    = "*"
  source_address_prefixes     = [for i, v in local.subnets : v]
  destination_address_prefix  = "*"
  access                      = "Deny"
  direction                   = "Outbound"
}


