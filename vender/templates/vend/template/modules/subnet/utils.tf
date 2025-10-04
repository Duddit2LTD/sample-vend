module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

data "azurerm_resources" "networks" {
  type = "Microsoft.Network/virtualNetworks"
}

data "azurerm_resources" "routetables" {
  type = "Microsoft.Network/routeTables"
}

data "azurerm_resources" "nsgs" {
  type = "Microsoft.Network/networkSecurityGroups"
}

data "azurerm_route_table" "routetable" {
  name                = [for x in data.azurerm_resources.routetables.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "network-route")][0]
  resource_group_name = [for x in data.azurerm_resources.routetables.resources : x.resource_group_name if x.location == module.region.location_cli][0]
}

data "azurerm_virtual_network" "vnet" {
  name                = [for x in data.azurerm_resources.networks.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "TEST")==false][0]
  resource_group_name = [for x in data.azurerm_resources.networks.resources : x.resource_group_name if x.location == module.region.location_cli][0]
}

data "azurerm_subnet" "subnets" {
  for_each = toset(data.azurerm_virtual_network.vnet.subnets)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_virtual_network.vnet.resource_group_name
}

data "azurerm_network_security_group" "nsg" {
  name                = [for x in data.azurerm_resources.nsgs.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "network-nsg")][0]
  resource_group_name = [for x in data.azurerm_resources.nsgs.resources : x.resource_group_name if x.location == module.region.location_cli][0]
}

locals {

  virtual_network_name = [for x in data.azurerm_resources.networks.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "TEST")==false][0]
  virtual_network_id   = [for x in data.azurerm_resources.networks.resources : x.id if x.location == module.region.location_cli && endswith(x.name, "TEST")==false][0]
  virtual_network_rg   = [for x in data.azurerm_resources.networks.resources : x.resource_group_name if x.location == module.region.location_cli][0]

  default_route_name = [for x in data.azurerm_resources.routetables.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "network-route")][0]
  default_route_id   = [for x in data.azurerm_resources.routetables.resources : x.id if x.location == module.region.location_cli && endswith(x.name, "network-route")][0]
  default_route_rg   = [for x in data.azurerm_resources.nsgs.resources : x.resource_group_name if x.location == module.region.location_cli][0]

  default_nsg_name = [for x in data.azurerm_resources.nsgs.resources : x.name if x.location == module.region.location_cli && endswith(x.name, "network-nsg")][0]
  default_nsg_id   = [for x in data.azurerm_resources.nsgs.resources : x.id if x.location == module.region.location_cli && endswith(x.name, "network-nsg")][0]
  default_nsg_rg   = [for x in data.azurerm_resources.nsgs.resources : x.resource_group_name if x.location == module.region.location_cli][0]

  app_rt_name = replace(local.default_route_name, "network-route", "app-${var.application}-route")

  firewall_ip = [for x in data.azurerm_route_table.routetable.route : x.next_hop_in_ip_address if x.name == "Default"][0]

  subnets = length(var.cidrs) > 0 ? { for i in range(length(var.cidrs)) : "${var.application}-${var.tiers[i]}" => var.cidrs[i] } : { "${var.application}" = var.cidr }

  inject_route_tables = merge([
      for x in data.azurerm_resources.routetables.resources:
      {
        for i,v in local.subnets:
          "${x.name}-${i}" => { rt_name = x.name, rt_rg = x.resource_group_name, name = i, subnet = v}
      } if x.location == module.region.location_cli && endswith(x.name, "app-${var.application}-route") == false && (endswith(x.name, "network-route") || length(regexall(x.name,"*.app-.*-route$"))>0)
    ]...)

  existing_ordinal = try(floor(min([for x in data.azurerm_network_security_group.nsg.security_rule : tonumber(x.priority) if startswith(lower(x.name),lower(var.application))]...) /100 ) * 100,4096)
  sorted_ordinals = sort(toset([for x in data.azurerm_network_security_group.nsg.security_rule : (floor(tonumber(tonumber(x.priority)/100)) * 100) ]))
  sorted_first_gap = [for i in range(0, length(local.sorted_ordinals)-1) : 200 + (floor(tonumber(local.sorted_ordinals[i]/100)) * 100) if floor(tonumber(local.sorted_ordinals[i+1]/100)) * 100 > 100 + (floor(tonumber(local.sorted_ordinals[i]/100)) * 100)][0]
  nsg_ordinal = min(local.existing_ordinal, local.sorted_first_gap)

  inbound_rules  = { for x in var.test_rules : "${var.application}-${x.name}-Testing-In" => x if lower(x.direction) == "inbound" }
  outbound_rules = { for x in var.test_rules : "${var.application}-${x.name}-Testing-Out" => x if lower(x.direction) == "outbound" }
}
