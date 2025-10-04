resource "random_uuid" "tf_role_appowners" {}
resource "random_uuid" "tf_role_networkmanagement" {}
resource "random_uuid" "tf_role_securityops" {}
resource "random_uuid" "tf_role_subscriptionowners" {}
resource "random_uuid" "tf_role_devops_contributor" {}
resource "random_uuid" "tf_role_restricted_dns_contributor" {}

data "azuread_client_config" "current" {}
data "azurerm_client_config" "current" {}

data "azurerm_management_group" "tf_mg_root" {
  name = var.root_mg_id
}

data "azurerm_management_group" "tf_mg_landingzones" {
  name = var.landingzones_mg_id
}

data "azurerm_management_group" "tf_mg_sandbox" {
  name = var.sandbox_mg_id
}

resource "azurerm_role_definition" "tf_role_appowners" {
  # checkov:skip=CKV_AZURE_39: Goes against Enterprise Scale recommendations - this custom role is direct from recommended CAF documented best practice.
  count              = var.global_setup ? 1 : 0
  role_definition_id = random_uuid.tf_role_appowners.result
  name               = "${var.company_name}-cicd-vend-Application-Owners"
  scope              = data.azurerm_management_group.tf_mg_root.id
  description        = "Contributor role granted for application/operations team at resource group level"

  permissions {
    actions = ["*"]
    not_actions = [
      "Microsoft.Authorization/*/write",
      "Microsoft.Network/publicIPAddresses/write",
      "Microsoft.Network/virtualNetworks/write",
      "Microsoft.KeyVault/locations/deletedVaults/purge/action",
      "Microsoft.Network/vpnGateways/*",
      "Microsoft.Network/expressRouteCircuits/*",
      "Microsoft.Network/routeTables/write",
      "Microsoft.Network/vpnSites/*",
      "Microsoft.Network/bastionHosts/*",
      "Microsoft.Network/connections/*",
      "Microsoft.Network/ddosProtectionPlans/*",
      "Microsoft.Network/firewallPolicies/*",
      "Microsoft.Network/virtualWans/*",
      "Microsoft.Network/azureFirewalls/*",
      "Microsoft.Network/securityPartnerProviders/*",
      "Microsoft.Network/virtualNetworkGateways/*",
      "Microsoft.Network/vpnServerConfigurations/*",
      "Microsoft.Network/virtualRouters/*",
      "Microsoft.Network/expressRouteCrossConnections/*",
      "Microsoft.Network/ExpressRoutePorts/*",
    ]
    data_actions     = [
      # Storage Blob Data Contributor (needed for a dev support team member to get into TF containers or read data sets)
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/delete",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/move/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/add/action",
      # Key vault Reader: Read metadata of key vaults and its certificates, keys, and secrets. Cannot read sensitive values such as secret contents or key material.
      "Microsoft.KeyVault/vaults/*/read",
      "Microsoft.KeyVault/vaults/secrets/readMetadata/action"            
    ]
    not_data_actions = []
  }
  assignable_scopes = [
    data.azurerm_management_group.tf_mg_root.id,
  ]

  lifecycle {
    ignore_changes = [
      scope
    ]
  }
}

resource "azurerm_role_definition" "tf_role_networkmanagement" {
  count              = var.global_setup ? 1 : 0
  role_definition_id = random_uuid.tf_role_networkmanagement.result
  name               = "${var.company_name}-cicd-vend-Network-Management"
  scope              = data.azurerm_management_group.tf_mg_root.id
  description        = "Platform-wide global connectivity management: virtual networks, UDRs, NSGs, NVAs, VPN, Azure ExpressRoute, and others"

  permissions {
    actions = [
      "*/read",
      "Microsoft.Network/*",
      "Microsoft.Resources/deployments/*",
      "Microsoft.Support/*"
    ]
    not_actions      = []
    data_actions     = []
    not_data_actions = []
  }

  assignable_scopes = [
    data.azurerm_management_group.tf_mg_root.id
  ]

  lifecycle {
    ignore_changes = [
      scope
    ]
  }
}

resource "azurerm_role_definition" "tf_role_securityops" {
  count              = var.global_setup ? 1 : 0
  role_definition_id = random_uuid.tf_role_securityops.result
  name               = "${var.company_name}-cicd-vend-Security-Operations"
  scope              = data.azurerm_management_group.tf_mg_root.id
  description        = "Security Administrator role with a horizontal view across the entire Azure estate and the Azure Key Vault purge policy."

  permissions {
    actions = [
      "*/read",
      "*/register/action",
      "Microsoft.KeyVault/locations/deletedVaults/purge/action",
      "Microsoft.PolicyInsights/*",
      "Microsoft.Authorization/policyAssignments/*",
      "Microsoft.Authorization/policyDefinitions/*",
      "Microsoft.Authorization/policyExemptions/*",
      "Microsoft.Authorization/policySetDefinitions/*",
      "Microsoft.Insights/alertRules/*",
      "Microsoft.Resources/deployments/*",
      "Microsoft.Security/*",
      "Microsoft.Support/*"
    ]
    not_actions      = []
    data_actions     = [
      "Microsoft.KeyVault/vaults/*"      
    ]
    not_data_actions = []
  }

  assignable_scopes = [
    data.azurerm_management_group.tf_mg_root.id
  ]

  lifecycle {
    ignore_changes = [
      scope
    ]
  }
}

resource "azurerm_role_definition" "tf_role_subscriptionowners" {
  # checkov:skip=CKV_AZURE_39: Goes against Enterprise Scale
  count              = var.global_setup ? 1 : 0
  role_definition_id = random_uuid.tf_role_subscriptionowners.result
  name               = "${var.company_name}-cicd-vend-Subscription-Owner"
  scope              = data.azurerm_management_group.tf_mg_root.id

  description = "Delegated role for subscription owner generated from subscription Owner role"

  permissions {
    actions = ["*"]
    not_actions = [
      "Microsoft.Authorization/*/write",
      "Microsoft.Network/vpnGateways/*",
      "Microsoft.Network/expressRouteCircuits/*",
      "Microsoft.Network/routeTables/write",
      "Microsoft.Network/vpnSites/*",
      "Microsoft.Network/bastionHosts/*",
      "Microsoft.Network/connections/*",
      "Microsoft.Network/ddosProtectionPlans/*",
      "Microsoft.Network/firewallPolicies/*",
      "Microsoft.Network/virtualWans/*",
      "Microsoft.Network/azureFirewalls/*",
      "Microsoft.Network/securityPartnerProviders/*",
      "Microsoft.Network/virtualNetworkGateways/*",
      "Microsoft.Network/vpnServerConfigurations/*",
      "Microsoft.Network/virtualRouters/*",
      "Microsoft.Network/expressRouteCrossConnections/*",
      "Microsoft.Network/ExpressRoutePorts/*",
    ]
    data_actions     = []
    not_data_actions = []
  }

  assignable_scopes = [
    data.azurerm_management_group.tf_mg_root.id,
  ]

  lifecycle {
    ignore_changes = [
      scope
    ]
  }
}

resource "azurerm_role_definition" "tf_role_lz_contributor" {
  # checkov:skip=CKV_AZURE_39: Goes against Enterprise Scale
  count              = var.global_setup ? 1 : 0
  role_definition_id = random_uuid.tf_role_devops_contributor.result
  name               = "${var.company_name}-cicd-vend-DevOps-LandingZone-Role"
  scope              = data.azurerm_management_group.tf_mg_root.id
  description        = "Custom role - Grants control to facilitate devops principals excluding connectivity components such as vpn etc"

  permissions {
    actions = ["*"]
    not_actions = [
      "Microsoft.Network/bastionHosts/*",
      "Microsoft.Network/vpnGateways/*",
      "Microsoft.Network/expressRouteCircuits/*",
#      "Microsoft.Network/routeTables/write",
      "Microsoft.Network/vpnSites/*",
      "Microsoft.Network/bastionHosts/*",
      "Microsoft.Network/connections/*",
      "Microsoft.Network/ddosProtectionPlans/*",
      "Microsoft.Network/firewallPolicies/*",
      "Microsoft.Network/virtualWans/*",
      "Microsoft.Network/azureFirewalls/*",
      "Microsoft.Network/securityPartnerProviders/*",
      "Microsoft.Network/virtualNetworkGateways/*",
      "Microsoft.Network/vpnServerConfigurations/*",
      "Microsoft.Network/virtualRouters/*",
      "Microsoft.Network/expressRouteCrossConnections/*",
      "Microsoft.Network/ExpressRoutePorts/*",
    ]
    data_actions     = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/delete",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/move/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/add/action",
      "Microsoft.KeyVault/vaults/*"
    ]
    not_data_actions = []
  }

  assignable_scopes = [
    data.azurerm_management_group.tf_mg_root.id,
  ]

  lifecycle {
    ignore_changes = [
      scope
    ]
  }
}

data "azurerm_resource_group" "tf_rg_pdns" {
  provider = azurerm.dns
  name     = var.private_dns_zone_resource_group
}

resource "azurerm_role_definition" "tf_role_elz_pdns_restricted_contributor" {
  count              = var.global_setup ? 1 : 0
  name               = "${var.company_name}-cicd-vend-Private-DNS-Zone-Restricted-Contributor"
  role_definition_id = random_uuid.tf_role_restricted_dns_contributor.result
  scope              = data.azurerm_resource_group.tf_rg_pdns.id
  description        = "Custom role - Restricted DNS contributor role to support management of private endpoint dns entries and their records"
  permissions {
    actions = [
      "Microsoft.Resources/subscriptions/resourceGroups/read",
      "Microsoft.Network/privateDnsZones/read",
      "Microsoft.Network/privateDnsZones/join/action",
      "Microsoft.Network/privateDnsZones/A/*",
      "Microsoft.Network/privateDnsZones/AAAA/*",
      "Microsoft.Network/privateDnsZones/CNAME/*",
      "Microsoft.Network/privateDnsZones/CNAME/*",
      "Microsoft.Network/privateDnsOperationResults/*",
      "Microsoft.Network/privateDnsOperationStatuses/*",
      "Microsoft.Authorization/*/read"
    ]
    not_actions      = []
    data_actions     = []
    not_data_actions = []
  }

  assignable_scopes = [
    data.azurerm_resource_group.tf_rg_pdns.id,
  ]

  lifecycle {
    ignore_changes = [
      scope
    ]
  }
}

resource "terraform_data" "initial_owner" {
  input = data.azurerm_client_config.current.object_id
  lifecycle {
    ignore_changes = [input]
  }
}

resource "azuread_group" "tf_group_pdns_contributors" {
  count              = var.global_setup ? 1 : 0
  display_name       = "${var.company_name}-cicd-vend-Private-DNS-Contributors"
  mail_enabled       = false
  security_enabled   = true
  assignable_to_role = false
  owners             = tolist(toset([data.azurerm_client_config.current.object_id, terraform_data.initial_owner.output]))
  lifecycle {
    ignore_changes = [owners]
  }
}

resource "azurerm_role_assignment" "tf_group_pdns_contributors_pdnscontrib" {
  count                = var.global_setup ? 1 : 0
  provider             = azurerm.dns
  scope                = data.azurerm_resource_group.tf_rg_pdns.id
  role_definition_id   = azurerm_role_definition.tf_role_elz_pdns_restricted_contributor[0].role_definition_resource_id
  principal_id         = azuread_group.tf_group_pdns_contributors[0].object_id
}

resource "azuread_group" "tf_group_bastion_users" {
  for_each           = var.global_setup ? var.connectivity : map(object(null))
  display_name       = "${var.company_name}-cicd-${each.key}-vend-Bastion-Users"
  mail_enabled       = false
  security_enabled   = true
  assignable_to_role = false
  owners             = tolist(toset([data.azurerm_client_config.current.object_id, terraform_data.initial_owner.output]))
  provisioner "local-exec" {
    command = "sleep 90"
  }
  lifecycle {
    ignore_changes = [owners]
  }
}

data "azurerm_role_definition" "role_id_reader" {
  name = "Reader"
}

resource "random_uuid" "bastion_rbac" {
  for_each = var.global_setup ? var.connectivity : tomap({})
}

resource "terraform_data" "bastion_role_definition_id" {
  input = data.azurerm_role_definition.role_id_reader.id
  triggers_replace = [
    data.azurerm_role_definition.role_id_reader.id
  ]
}

resource "azapi_resource" "bastion_rbac" {
  for_each  = var.BOOTSTRAP == false && var.global_setup ? var.connectivity : tomap({})
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = random_uuid.bastion_rbac[each.key].result
  parent_id = each.value.bastion_resource_group_id
  body = jsonencode({
    properties = {
      description      = "Bastion Reader Permission"
      principalId      = azuread_group.tf_group_bastion_users[each.key].object_id
      principalType    = "Group"
      roleDefinitionId = data.azurerm_role_definition.role_id_reader.id
    }
  })
  lifecycle {
    ignore_changes       = [body]
    replace_triggered_by = [terraform_data.bastion_role_definition_id.output]
  }
}


resource "azuread_group" "tf_group_monitor_contributors" {
  for_each           = var.global_setup ? var.management.logging : map(object(null))
  display_name       = "${var.company_name}-cicd-${each.key}-vend-Monitor-Contributors"
  mail_enabled       = false
  security_enabled   = true
  assignable_to_role = false
  owners             = tolist(toset([data.azurerm_client_config.current.object_id, terraform_data.initial_owner.output]))
  provisioner "local-exec" {
    command = "sleep 90"
  }
  lifecycle {
    ignore_changes = [owners]
  }
}

data "azurerm_role_definition" "role_id_monitorcontrib" {
  name = "Monitoring Contributor"
}

resource "random_uuid" "monitor_rbac" {
  for_each = var.global_setup ? var.management.logging : tomap({})
}

resource "terraform_data" "monitor_role_definition_id" {
  input = data.azurerm_role_definition.role_id_monitorcontrib.id
  triggers_replace = [
    data.azurerm_role_definition.role_id_monitorcontrib.id
  ]
}

resource "azapi_resource" "monitor_rbac" {
  for_each  = var.BOOTSTRAP == false && var.global_setup ? var.management.logging : tomap({})
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = random_uuid.monitor_rbac[each.key].result
  parent_id = "/subscriptions/${each.value.subscription_id}/resourceGroups/${each.value.resource_group_name}"
  body = jsonencode({
    properties = {
      description      = "Monitor Contributor Permission"
      principalId      = azuread_group.tf_group_monitor_contributors[each.key].object_id
      principalType    = "Group"
      roleDefinitionId = data.azurerm_role_definition.role_id_monitorcontrib.id
    }
  })
  lifecycle {
    ignore_changes       = [body]
    replace_triggered_by = [terraform_data.monitor_role_definition_id.output]
  }
}

data "azurerm_role_definition" "role_id_logcontrib" {
  name = "Log Analytics Contributor"
}

resource "random_uuid" "log_rbac" {
  for_each = var.global_setup ? var.management.logging : tomap({})
}

resource "terraform_data" "log_role_definition_id" {
  input = data.azurerm_role_definition.role_id_logcontrib.id
  triggers_replace = [
    data.azurerm_role_definition.role_id_logcontrib.id
  ]
}

resource "azapi_resource" "log_rbac" {
  for_each  = var.BOOTSTRAP == false && var.global_setup ? var.management.logging : tomap({})
  type      = "Microsoft.Authorization/roleAssignments@2022-04-01"
  name      = random_uuid.log_rbac[each.key].result
  parent_id = "/subscriptions/${each.value.subscription_id}/resourceGroups/${each.value.resource_group_name}"
  body = jsonencode({
    properties = {
      description      = "Log Analytics Contributor Permission"
      principalId      = azuread_group.tf_group_monitor_contributors[each.key].object_id
      principalType    = "Group"
      roleDefinitionId = data.azurerm_role_definition.role_id_logcontrib.id
    }
  })
  lifecycle {
    ignore_changes       = [body]
    replace_triggered_by = [terraform_data.log_role_definition_id.output]
  }
}