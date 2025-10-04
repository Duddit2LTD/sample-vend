# Rubrik Tenant onboarding
#
# Provides initial setup of Rubrik for tenant, and installs custom roles ready for onboarding subscriptions at vend time.

data "polaris_account" "account" {}
data "polaris_deployment" "deployment" {}

data "azuread_service_principal" "Rubrik" {
  display_name = "Rubrik Cloud Integration -freshfields"
}

locals {
  # Known polaris features
  polaris_features = {
    azuresql        = "AZURE_SQL_DB_PROTECTION"
    azuresqlmi      = "AZURE_SQL_MI_PROTECTION"
    azurearchive    = "CLOUD_NATIVE_ARCHIVAL"
    azurearchivecmk = "CLOUD_NATIVE_ARCHIVAL_ENCRYPTION"
    cloudnative     = "CLOUD_NATIVE_PROTECTION"
    exocompute      = "EXOCOMPUTE"
  }
}

data "polaris_azure_permissions" "features" {
  for_each = var.global_setup && var.BOOTSTRAP == false ? local.polaris_features : {}
  feature  = each.value
}

resource "azurerm_role_definition" "rubrikroles_sub" {
  # checkov:skip=CKV_AZURE_39: May not comply but Rubrik mandate
  for_each = var.global_setup && var.BOOTSTRAP == false ? local.polaris_features : {}
  name     = "rubrik-${each.key}-sub"
  scope    = data.azurerm_management_group.tf_mg_root.id

  permissions {
    actions          = data.polaris_azure_permissions.features[each.key].subscription_actions
    data_actions     = data.polaris_azure_permissions.features[each.key].subscription_data_actions
    not_actions      = data.polaris_azure_permissions.features[each.key].subscription_not_actions
    not_data_actions = data.polaris_azure_permissions.features[each.key].subscription_not_data_actions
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

resource "azurerm_role_definition" "rubrikroles_rg" {
  # checkov:skip=CKV_AZURE_39: May not comply but Rubrik mandate
  for_each = var.global_setup && var.BOOTSTRAP == false ? local.polaris_features : {}
  name     = "rubrik-${each.key}-rg"
  scope    = data.azurerm_management_group.tf_mg_root.id

  permissions {
    actions          = data.polaris_azure_permissions.features[each.key].resource_group_actions
    data_actions     = data.polaris_azure_permissions.features[each.key].resource_group_data_actions
    not_actions      = data.polaris_azure_permissions.features[each.key].resource_group_not_actions
    not_data_actions = data.polaris_azure_permissions.features[each.key].resource_group_not_data_actions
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

resource "azurerm_role_definition" "rubrikroles_cces_sub" {
  count              = var.global_setup && var.BOOTSTRAP == false? 1 : 0
  name               = "rubrik-cces-sub"
  scope    = data.azurerm_management_group.tf_mg_root.id

  permissions {
    actions = [
      "Microsoft.Compute/disks/read",
      "Microsoft.Compute/disks/write",
      "Microsoft.Compute/disks/delete",
      "Microsoft.Compute/disks/beginGetAccess/action",
      "Microsoft.Compute/disks/endGetAccess/action",
      "Microsoft.Compute/locations/vmSizes/read",
      "Microsoft.Compute/skus/read",
      "Microsoft.Compute/snapshots/read",
      "Microsoft.Compute/snapshots/write",
      "Microsoft.Compute/snapshots/delete",
      "Microsoft.Compute/snapshots/beginGetAccess/action",
      "Microsoft.Compute/snapshots/endGetAccess/action",
      "Microsoft.Compute/virtualMachines/delete",
      "Microsoft.Compute/virtualMachines/instanceView/read",
      "Microsoft.Compute/virtualMachines/powerOff/action",
      "Microsoft.Compute/virtualMachines/restart/action",
      "Microsoft.Compute/virtualMachines/start/action",
      "Microsoft.Compute/virtualMachines/read",
      "Microsoft.Compute/virtualMachines/write",
      "Microsoft.Compute/availabilitySets/read",
      "Microsoft.Compute/diskEncryptionSets/read",
      "Microsoft.Compute/galleries/images/versions/read",
      "Microsoft.Compute/images/read",
      "Microsoft.Compute/virtualMachines/extensions/write",
      "Microsoft.Network/applicationSecurityGroups/joinIpConfiguration/action",
      "Microsoft.Network/applicationSecurityGroups/joinNetworkSecurityRule/action",
      "Microsoft.Network/applicationSecurityGroups/listIpConfigurations/action",
      "Microsoft.Network/applicationSecurityGroups/read",
      "Microsoft.Network/networkInterfaces/delete",
      "Microsoft.Network/networkInterfaces/ipconfigurations/read",
      "Microsoft.Network/networkInterfaces/join/action",
      "Microsoft.Network/networkInterfaces/read",
      "Microsoft.Network/networkInterfaces/write",
      "Microsoft.Network/networkSecurityGroups/join/action",
      "Microsoft.Network/networkSecurityGroups/read",
      "Microsoft.Network/virtualNetworks/read",
      "Microsoft.Network/virtualNetworks/subnets/read",
      "Microsoft.Network/virtualNetworks/subnets/join/action",
      "Microsoft.Network/networkSecurityGroups/write",
      "Microsoft.Network/networkSecurityGroups/delete",
      "Microsoft.Resources/checkResourceName/action",
      "Microsoft.Resources/subscriptions/locations/read",
      "Microsoft.Resources/subscriptions/resourceGroups/read",
      "Microsoft.Resources/subscriptions/resourceGroups/resources/read",
      "Microsoft.Resources/subscriptions/resources/read",
      "Microsoft.Resources/subscriptions/resourceGroups/write",
      "Microsoft.Authorization/locks/*",
      "Microsoft.KeyVault/vaults/deploy/action",
      "Microsoft.Storage/storageAccounts/write",
      "Microsoft.Storage/storageAccounts/listServiceSas/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/delete",
      "Microsoft.Storage/storageAccounts/read",
      "Microsoft.Storage/storageAccounts/listkeys/action",
      "Microsoft.ManagedIdentity/userAssignedIdentities/read",
      "Microsoft.ManagedIdentity/userAssignedIdentities/assign/action",
    ]
    not_actions      = []
    data_actions     = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/delete",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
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

resource "azurerm_role_definition" "rubrikroles_cces_data" {
  count              = var.global_setup && var.BOOTSTRAP == false? 1 : 0
  name               = "rubrik-cces-data"
  scope    = data.azurerm_management_group.tf_mg_root.id

  permissions {
    actions = [
      "Microsoft.Storage/storageAccounts/blobServices/generateUserDelegationKey/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/delete",
      "Microsoft.Storage/storageAccounts/blobServices/containers/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/immutabilityPolicies/lock/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/immutabilityPolicies/extend/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/immutabilityPolicies/delete",
      "Microsoft.Storage/storageAccounts/blobServices/containers/immutabilityPolicies/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/immutabilityPolicies/read"
    ]
    not_actions      = []
    data_actions     = [
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/read",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/write",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/delete",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/deleteBlobVersion/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/move/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/add/action",
      "Microsoft.Storage/storageAccounts/blobServices/containers/blobs/immutableStorage/runAsSuperUser/action"      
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

output "rubrik-data" {
  sensitive = true
  value = {
    polaris_features  = var.global_setup && var.BOOTSTRAP == false ? local.polaris_features : null
    polaris_sub_roles = var.global_setup && var.BOOTSTRAP == false ? azurerm_role_definition.rubrikroles_sub : null
    polaris_rg_roles  = var.global_setup && var.BOOTSTRAP == false ? azurerm_role_definition.rubrikroles_rg : null
    polaris_cces_sub  = var.global_setup && var.BOOTSTRAP == false ? azurerm_role_definition.rubrikroles_cces_sub[0] : null
    polaris_cces_data = var.global_setup && var.BOOTSTRAP == false ? azurerm_role_definition.rubrikroles_cces_data[0] : null
    polaris_ips       = var.global_setup && var.BOOTSTRAP == false ? data.polaris_deployment.deployment.ip_addresses : null
    polaris_service   = var.global_setup && var.BOOTSTRAP == false ? data.azuread_service_principal.Rubrik.object_id : null
  }
}
