data "azapi_resource_id" "bastionvnet" {
  count       = var.bastion_vnet_id != "" ? 1 : 0
  type        = "Microsoft.Network/virtualNetworks@2023-09-01"
  resource_id = var.bastion_vnet_id
}

data "azurerm_virtual_network" "bastionvnet" {
  provider            = azurerm.hub
  count               = var.bastion_resource_group_name != "" && var.bastion_vnet_name != "" ? 1 : 0
  resource_group_name = data.azapi_resource_id.bastionvnet[0].resource_group_name
  name                = data.azapi_resource_id.bastionvnet[0].name
}

data "azurerm_subnet" "bastionsubnet" {
  provider             = azurerm.hub
  count                = var.bastion_resource_group_name != "" && var.bastion_vnet_name != "" ? 1 : 0
  resource_group_name  = data.azapi_resource_id.bastionvnet[0].resource_group_name
  virtual_network_name = data.azapi_resource_id.bastionvnet[0].name
  name                 = "AzureBastionSubnet"
}

data "azurerm_virtual_network" "hub_network" {
  provider            = azurerm.hub
  count               = var.hub_vnet_id != null ? 1 : 0
  name                = split("/", var.hub_vnet_id)[length(split("/", var.hub_vnet_id)) - 1]
  resource_group_name = split("/", var.hub_vnet_id)[4]
}

module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

module "naming_network" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix), "network"])
}

resource "azurerm_resource_group" "watcherrg" {
  count    = var.network_watcher_enabled && var.create_watcher_rg ? 1 : 0
  location = module.region.location
  name     = "NetworkWatcherRG"
  tags = merge(
    var.tags,
    {
      "description" = "Network watchers",
      "component"   = "${var.name_prefix}"
  })
  timeouts {
    create = "50m"
    read   = "50m"
  }
}

resource "azurerm_resource_group" "networkrg" {
  location = module.region.location
  name     = module.naming_network.resource_group.name
  tags = merge(
    var.tags,
    {
      "description" = "Network components for ${var.name_prefix}",
      "component"   = "${var.name_prefix}"
  })
}

resource "azurerm_network_watcher" "netwatcher" {
  depends_on          = [azurerm_resource_group.networkrg, azurerm_resource_group.watcherrg]
  count               = var.network_watcher_enabled ? 1 : 0
  name                = "NetworkWatcher_${module.region.location_cli}"
  location            = azurerm_resource_group.networkrg.location
  resource_group_name = "NetworkWatcherRG"
  timeouts {
    create = "50m"
    read   = "50m"
  }
  tags = merge(
    var.tags,
    {
      "description" = "Network Watcher",
      "component"   = "${var.name_prefix}"
  })     
}

resource "azurerm_virtual_network" "vnetspoke" {
  # checkov:skip=CKV_AZURE_183: Incorrect detection
  depends_on          = [azurerm_network_watcher.netwatcher]
  location            = azurerm_resource_group.networkrg.location
  resource_group_name = azurerm_resource_group.networkrg.name
  name                = module.naming_network.virtual_network.name
  address_space       = [var.vnet_address_space]
  dns_servers         = var.dnsservers
  dynamic "ddos_protection_plan" {
    for_each = var.ddos_id != null ? range(1) : range(0)
    iterator = v
    content {
      id     = var.ddos_id
      enable = true
    }
  }
  tags = var.tags
}

## Standard NSG rules
locals {
  bastion_rules = [
    {
      name                 = "Allow-BastionSSH-Inbound"
      priority             = var.baseline_ordinal
      access               = "Allow"
      direction            = "Inbound"
      destinationPortRange = "22"
      protocol             = "Tcp"
      sourceAddressPrefix  = data.azurerm_subnet.bastionsubnet[0].address_prefixes[0]
      sourcePortRange      = "*"
    },
    {
      name                 = "Allow-BastionRDP-TCP-Inbound"
      priority             = var.baseline_ordinal + 1
      access               = "Allow"
      direction            = "Inbound"
      destinationPortRange = "3389"
      protocol             = "Tcp"
      sourceAddressPrefix  = data.azurerm_subnet.bastionsubnet[0].address_prefixes[0]
      sourcePortRange      = "*"
    },
    {
      name                 = "Allow-BastionRDP-UDP-Inbound"
      priority             = var.baseline_ordinal + 2
      access               = "Allow"
      direction            = "Inbound"
      destinationPortRange = "3389"
      protocol             = "Udp"
      sourceAddressPrefix  = data.azurerm_subnet.bastionsubnet[0].address_prefixes[0]
      sourcePortRange      = "*"
    }
  ]

  predefined_rules = [
    /*
    {
      name                       = "Allow-DNS-TCP-Outbound"
      priority                   = var.baseline_ordinal + 3
      access                     = "Allow"
      direction                  = "Outbound"
      destinationAddressPrefix   = var.dnsservers != null ? null : "168.63.129.16" # Azure DNS (pointless rule due to only being able to deny, but kept to show intent)
      destinationAddressPrefixes = var.dnsservers != null ? var.dnsservers : null
      destinationPortRange       = "53"
      protocol                   = "Tcp"
      sourcePortRange            = "*"
    },
    {
      name                       = "Allow-DNS-UDP-Outbound"
      priority                   = var.baseline_ordinal + 4
      access                     = "Allow"
      direction                  = "Outbound"
      destinationAddressPrefix   = var.dnsservers != null ? null : "168.63.129.16" # Azure DNS (pointless rule due to only being able to deny, but kept to show intent)
      destinationAddressPrefixes = var.dnsservers != null ? var.dnsservers : null
      destinationPortRange       = "53"
      protocol                   = "Udp"
      sourcePortRange            = "*"
    },*/
    {
      name                            = "Allow-CICD-HTTP-Outbound"
      priority                        = var.baseline_ordinal + 3
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefix        = "*"
      destinationPortRange            = "80"
      protocol                        = "Tcp"
      sourcePortRange                 = "*"
      sourceApplicationSecurityGroups = ["cicdagents"]
    },
    {
      name                            = "Allow-CICD-HTTPS-Outbound"
      priority                        = var.baseline_ordinal + 4
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefix        = "*"
      destinationPortRange            = "443"
      protocol                        = "Tcp"
      sourcePortRange                 = "*"
      sourceApplicationSecurityGroups = ["cicdagents"]
    },
    {
      name                     = "Allow-AzurePlatform-Outbound"
      priority                 = 4095
      access                   = "Allow"
      direction                = "Outbound"
      destinationAddressPrefix = "168.63.129.16"
      destinationPortRange     = "*"
      protocol                 = "*"
      sourcePortRange          = "*"
    },
    # {
    #   name                 = "Deny-All-Inbound"
    #   priority             = 4096
    #   access               = "Deny"
    #   direction            = "Inbound"
    #   destinationPortRange = "*"
    #   protocol             = "*"
    #   sourceAddressPrefix  = "*"
    #   sourcePortRange      = "*"
    # },
    # {
    #   name                     = "Deny-All-Outbound"
    #   priority                 = 4096
    #   access                   = "Deny"
    #   direction                = "Outbound"
    #   destinationAddressPrefix = "*"
    #   destinationPortRange     = "*"
    #   protocol                 = "*"
    #   sourceAddressPrefix      = "*"
    #   sourcePortRange          = "*"
    # }
  ]

  predefined_adc_rules = [
    {
      name                            = "Allow-NTP-UDP-Outbound"
      priority                        = var.baseline_ordinal + 50
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "123"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-RPCEPM-TCP-Outbound"
      priority                        = var.baseline_ordinal + 51
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "135"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-KerberosPW-TCP-Outbound"
      priority                        = var.baseline_ordinal + 52
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "464"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-KerberosPW-UDP-Outbound"
      priority                        = var.baseline_ordinal + 53
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "464"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-RPC-TCP-Outbound"
      priority                        = var.baseline_ordinal + 54
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "49152-65535"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-LDAP-TCP-Outbound"
      priority                        = var.baseline_ordinal + 55
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "389"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-LDAP-UDP-Outbound"
      priority                        = var.baseline_ordinal + 56
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "389"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-LDAPS-TCP-Outbound"
      priority                        = var.baseline_ordinal + 57
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "636"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-LDAPGC-TCP-Outbound"
      priority                        = var.baseline_ordinal + 58
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "3268"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-LDAPGCS-TCP-Outbound"
      priority                        = var.baseline_ordinal + 59
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "3269"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-DNS-TCP-Outbound-priv"
      priority                        = var.baseline_ordinal + 60
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "53"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "53"
    },
    {
      name                            = "Allow-DNS-TCP-Outbound-nonpriv"
      priority                        = var.baseline_ordinal + 61
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "53"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-DNS-UDP-Outbound-priv"
      priority                        = var.baseline_ordinal + 62
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "53"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "53"
    },
    {
      name                            = "Allow-DNS-UDP-Outbound-Nonpriv"
      priority                        = var.baseline_ordinal + 63
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "53"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-Kerberos-TCP-Outbound"
      priority                        = var.baseline_ordinal + 64
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "88"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-Kerberos-UDP-Outbound"
      priority                        = var.baseline_ordinal + 65
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "88"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-SMB-TCP-Outbound"
      priority                        = var.baseline_ordinal + 66
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "445"
      protocol                        = "Tcp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    },
    {
      name                            = "Allow-SMB-UDP-Outbound"
      priority                        = var.baseline_ordinal + 67
      access                          = "Allow"
      direction                       = "Outbound"
      destinationAddressPrefixes      = var.adcservers
      destinationPortRange            = "445"
      protocol                        = "Udp"
      sourceApplicationSecurityGroups = ["domainmember"]
      sourcePortRange                 = "49152-65535"
    }
  ]

  combinednsgrules = concat(
    var.deploy_nsg_baseline && length(data.azurerm_subnet.bastionsubnet) > 0 ? local.bastion_rules : null,
    var.deploy_nsg_baseline ? local.predefined_rules : null,
    var.deploy_nsg_baseline && length(var.adcservers) > 0 ? local.predefined_adc_rules : null,
  var.custom_nsg_rules)

  ## Loop through the list and look for asg names, and create a unique list of them...
  asgs = toset(concat(
    compact(flatten([for x in local.combinednsgrules : try(x.sourceApplicationSecurityGroups, null)])),
    compact(flatten([for x in local.combinednsgrules : try(x.destinationApplicationSecurityGroups, null)]))
  ))
}

resource "azurerm_network_security_group" "nsg" {
  name                = module.naming_network.network_security_group.name
  resource_group_name = azurerm_resource_group.networkrg.name
  location            = azurerm_resource_group.networkrg.location
  tags                = var.tags
}

resource "azurerm_network_watcher_flow_log" "nsg_flow_logs" {
  # checkov:skip=CKV_AZURE_12: Retention is defined as a variable
  count                = var.network_watcher_enabled ? 1 : 0
  depends_on           = [azurerm_resource_group.networkrg, azurerm_resource_group.watcherrg, azurerm_network_watcher.netwatcher, azurerm_network_security_group.nsg]
  name                 = "${azurerm_network_watcher.netwatcher[0].name}-logs"
  network_watcher_name = azurerm_network_watcher.netwatcher[0].name
  resource_group_name  = azurerm_network_watcher.netwatcher[0].resource_group_name

  network_security_group_id = azurerm_network_security_group.nsg.id
  storage_account_id        = var.flow_logs_storage_account_id
  enabled                   = true
  version                   = 2
  retention_policy {
    enabled = true
    days    = var.flow_logs_retention
  }

  traffic_analytics {
    enabled               = var.log_analytics_workspace_resource_id != null && var.log_analytics_workspace_id != null && var.log_analytics_workspace_region != null ? true : false
    workspace_id          = var.log_analytics_workspace_id
    workspace_region      = var.log_analytics_workspace_region
    workspace_resource_id = var.log_analytics_workspace_resource_id
    interval_in_minutes   = var.traffic_analytics_window
  }
  tags = merge(
    var.tags,
    {
      "description" = "Network flow logs",
      "component"   = "${var.name_prefix}"
  })      
}

resource "azurerm_route_table" "rt" {
  name                          = module.naming_network.route_table.name
  resource_group_name           = azurerm_resource_group.networkrg.name
  location                      = azurerm_resource_group.networkrg.location
  bgp_route_propagation_enabled = true
  tags                          = var.tags
}

resource "azurerm_route_table" "rt-plink" {
  name                          = replace(module.naming_network.route_table.name,"-network-route","-privatelink-route")
  resource_group_name           = azurerm_resource_group.networkrg.name
  location                      = azurerm_resource_group.networkrg.location
  bgp_route_propagation_enabled = true
  tags                          = var.tags
}

locals {
  routes = concat([
    {
      name   = "Default"
      prefix = "0.0.0.0/0"
      router = var.use_1918_routes ? "Internet" : var.hub_router_ip
    }],
    var.hub_router_ip != "Internet" && var.use_1918_routes ? [
      {
        name   = "RFC1918_10"
        prefix = "10.0.0.0/8"
        router = var.hub_router_ip
      },
      {
        name   = "RFC1918_192"
        prefix = "192.168.0.0/16"
        router = var.hub_router_ip
      },
      {
        name   = "RFC1918_172"
        prefix = "172.16.0.0/12"
        router = var.hub_router_ip
    }] : []
  )
}

resource "azurerm_route" "rt_fwroute" {
  count                  = var.hub_vnet_id != null ? length(local.routes) : 0
  name                   = local.routes[count.index].name
  resource_group_name    = azurerm_resource_group.networkrg.name
  route_table_name       = azurerm_route_table.rt.name
  address_prefix         = local.routes[count.index].prefix
  next_hop_in_ip_address = local.routes[count.index].router == "Internet" ? null : local.routes[count.index].router
  next_hop_type          = local.routes[count.index].router == "Internet" ? "Internet" : local.routes[count.index].router != null ? "VirtualAppliance" : "VirtualNetworkGateway"
}

resource "azurerm_route" "rt_fwroute_plink" {
  count                  = var.hub_vnet_id != null ? length(local.routes) : 0
  name                   = local.routes[count.index].name
  resource_group_name    = azurerm_resource_group.networkrg.name
  route_table_name       = azurerm_route_table.rt-plink.name
  address_prefix         = local.routes[count.index].prefix
  next_hop_in_ip_address = local.routes[count.index].router == "Internet" ? null : local.routes[count.index].router
  next_hop_type          = local.routes[count.index].router == "Internet" ? "Internet" : local.routes[count.index].router != null ? "VirtualAppliance" : "VirtualNetworkGateway"
}

locals {
  addrspace = tonumber(split("/", var.vnet_address_space)[1])
  calcprefix = var.private_link_subnet_size == local.addrspace ? local.addrspace : cidrsubnets(var.vnet_address_space, var.private_link_subnet_size - local.addrspace)[0]
}

resource "azurerm_subnet" "plink_subnet" {
  # checkov:skip=CKV2_AZURE_31: Subnet gets associated with nsg later
  count                                         = (var.private_link_subnet_override != null || var.private_link_subnet_size != 0) ? 1 : 0
  name                                          = "sn-privatelink"
  resource_group_name                           = azurerm_resource_group.networkrg.name
  virtual_network_name                          = azurerm_virtual_network.vnetspoke.name
  address_prefixes                              = [coalesce(var.private_link_subnet_override, local.calcprefix)]
  service_endpoints                             = ["Microsoft.Storage", "Microsoft.KeyVault"]
  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = false
}

resource "azurerm_subnet_network_security_group_association" "plink-nsg-assoc" {
  count                     = (var.private_link_subnet_override != "" || var.private_link_subnet_size != 0) ? 1 : 0
  subnet_id                 = azurerm_subnet.plink_subnet[0].id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_subnet_route_table_association" "plink-rt-assoc" {
  count          = (var.private_link_subnet_override != "" || var.private_link_subnet_size != 0) ? 1 : 0
  subnet_id      = azurerm_subnet.plink_subnet[0].id
  route_table_id = azurerm_route_table.rt-plink.id
}

resource "azurerm_application_security_group" "tf_asg_set" {
  for_each            = local.asgs
  name                = "asg-${each.key}"
  location            = azurerm_resource_group.networkrg.location
  resource_group_name = azurerm_resource_group.networkrg.name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "NsgRules" {
  for_each                                   = { for x in local.combinednsgrules : "${x.direction}-${x.priority}" => x }
  name                                       = each.value.name
  resource_group_name                        = azurerm_resource_group.networkrg.name
  network_security_group_name                = azurerm_network_security_group.nsg.name
  access                                     = each.value.access
  description                                = each.value.name
  destination_address_prefix                 = length(coalesce(lookup(each.value, "destinationApplicationSecurityGroups", []), [])) == 0 && length(coalesce(lookup(each.value, "destinationAddressPrefixes", []), [])) == 0 ? coalesce(lookup(each.value, "destinationAddressPrefix", null), var.vnet_address_space) : null
  destination_address_prefixes               = length(coalesce(lookup(each.value, "destinationApplicationSecurityGroups", []), [])) == 0 && length(coalesce(lookup(each.value, "destinationAddressPrefixes", []), [])) > 0 ? lookup(each.value, "destinationAddressPrefixes") : null
  destination_application_security_group_ids = length(coalesce(lookup(each.value, "destinationApplicationSecurityGroups", []), [])) > 0 ? [for i in each.value.destinationApplicationSecurityGroups : azurerm_application_security_group.tf_asg_set[i].id] : null
  destination_port_range                     = each.value.destinationPortRange
  direction                                  = each.value.direction
  priority                                   = each.value.priority
  protocol                                   = each.value.protocol
  source_address_prefix                      = length(coalesce(lookup(each.value, "sourceApplicationSecurityGroups", []), [])) == 0 && length(coalesce(lookup(each.value, "sourceAddressPrefixes", []), [])) == 0 ? coalesce(lookup(each.value, "sourceAddressPrefix", null), var.vnet_address_space) : null
  source_address_prefixes                    = length(coalesce(lookup(each.value, "sourceApplicationSecurityGroups", []), [])) == 0 && length(coalesce(lookup(each.value, "sourceAddressPrefixes", []), [])) > 0 ? lookup(each.value, "sourceAddressPrefixes") : null
  source_application_security_group_ids      = length(coalesce(lookup(each.value, "sourceApplicationSecurityGroups", []), [])) > 0 ? [for i in each.value.sourceApplicationSecurityGroups : azurerm_application_security_group.tf_asg_set[i].id] : null
  source_port_range                          = each.value.sourcePortRange

}

resource "time_sleep" "wait_30_seconds" {
  depends_on      = [azurerm_subnet.plink_subnet, azurerm_subnet_network_security_group_association.plink-nsg-assoc, azurerm_subnet_route_table_association.plink-rt-assoc]
  create_duration = "30s"
}

resource "azurerm_virtual_hub_connection" "connectionvhub" {
  depends_on                = [azurerm_subnet.plink_subnet, azurerm_subnet_network_security_group_association.plink-nsg-assoc, azurerm_subnet_route_table_association.plink-rt-assoc, time_sleep.wait_30_seconds]
  provider                  = azurerm.hub
  count                     = var.vwan_hub_id != null ? 1 : 0
  name                      = "${azurerm_virtual_network.vnetspoke.name}-${split("/", var.vwan_hub_id)[length(split("/", var.vwan_hub_id)) - 1]}"
  remote_virtual_network_id = azurerm_virtual_network.vnetspoke.id
  virtual_hub_id            = var.vwan_hub_id
  internet_security_enabled = true
  routing {
    associated_route_table_id = "${var.vwan_hub_id}/hubRouteTables/defaultRouteTable"
    propagated_route_table {
      route_table_ids = [var.propogate_routes ? "${var.vwan_hub_id}/hubRouteTables/defaultRouteTable" : "${var.vwan_hub_id}/hubRouteTables/noneRouteTable"]
    }
  }
}

resource "azurerm_virtual_network_peering" "spoke-peer-hub" {
  count                        = var.hub_vnet_id != null ? 1 : 0
  depends_on                   = [azurerm_subnet.plink_subnet, azurerm_subnet_network_security_group_association.plink-nsg-assoc, azurerm_subnet_route_table_association.plink-rt-assoc, time_sleep.wait_30_seconds]
  name                         = "${azurerm_virtual_network.vnetspoke.name}-${split("/", var.hub_vnet_id)[length(split("/", var.hub_vnet_id)) - 1]}"
  resource_group_name          = azurerm_resource_group.networkrg.name
  virtual_network_name         = azurerm_virtual_network.vnetspoke.name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = contains(data.azurerm_virtual_network.hub_network[0].subnets, "GatewaySubnet")
}

resource "azurerm_virtual_network_peering" "hub-peer-spoke" {
  provider                     = azurerm.hub
  count                        = var.hub_vnet_id != null ? 1 : 0
  depends_on                   = [azurerm_subnet.plink_subnet]
  name                         = "${split("/", var.hub_vnet_id)[length(split("/", var.hub_vnet_id)) - 1]}-${azurerm_virtual_network.vnetspoke.name}"
  resource_group_name          = split("/", var.hub_vnet_id)[4]
  virtual_network_name         = split("/", var.hub_vnet_id)[length(split("/", var.hub_vnet_id)) - 1]
  remote_virtual_network_id    = azurerm_virtual_network.vnetspoke.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = true
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "spoke-peer-bastion" {
  depends_on                = [data.azurerm_virtual_network.bastionvnet, azurerm_subnet.plink_subnet, azurerm_subnet_network_security_group_association.plink-nsg-assoc, azurerm_subnet_route_table_association.plink-rt-assoc, time_sleep.wait_30_seconds]
  count                     = var.bastion_resource_group_name != "" && var.bastion_vnet_name != "" && var.bastion_vnet_id != var.hub_vnet_id ? 1 : 0
  name                      = "${azurerm_virtual_network.vnetspoke.name}-${var.bastion_vnet_name}"
  resource_group_name       = azurerm_resource_group.networkrg.name
  virtual_network_name      = azurerm_virtual_network.vnetspoke.name
  remote_virtual_network_id = data.azurerm_virtual_network.bastionvnet[0].id
  lifecycle {
    ignore_changes = [remote_virtual_network_id]
  }
}

resource "azurerm_virtual_network_peering" "bastion-peer-spoke" {
  depends_on                = [data.azurerm_virtual_network.bastionvnet, azurerm_subnet.plink_subnet, azurerm_subnet_network_security_group_association.plink-nsg-assoc, azurerm_subnet_route_table_association.plink-rt-assoc, time_sleep.wait_30_seconds]
  provider                  = azurerm.hub
  count                     = var.bastion_resource_group_name != "" && var.bastion_vnet_name != "" && var.bastion_vnet_id != var.hub_vnet_id  ? 1 : 0
  name                      = "${var.bastion_vnet_name}-${azurerm_virtual_network.vnetspoke.name}"
  resource_group_name       = var.bastion_resource_group_name
  virtual_network_name      = var.bastion_vnet_name
  remote_virtual_network_id = azurerm_virtual_network.vnetspoke.id
}

module "private_dns_links" {
  source = "./pdnslink"
  providers = {
    azurerm = azurerm.dns
  }
  for_each              = var.pdns_zones != null ? var.pdns_zones.zones : {}
  resource_group_name   = var.pdns_zones.resource_group_name
  private_dns_zone_name = each.key
  virtual_network_name  = azurerm_virtual_network.vnetspoke.name
  virtual_network_id    = azurerm_virtual_network.vnetspoke.id
}
