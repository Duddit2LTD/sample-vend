# Devops managed identity roles and permissions
resource "azurerm_user_assigned_identity" "image_registry_uami" {
  count               = var.paired_storage_account == false ? 1 : 0
  name                = "${module.naming_cicd.container_registry.name_unique}-uami"
  resource_group_name = var.resource_group_name
  location            = module.region.location
}

// RBAC for CICD registry 
resource "azurerm_role_assignment" "tf_registry_keyvault_rbac" {
  count                = var.paired_storage_account == false && var.keyvault_enabled ? 1 : 0
  scope                = "${var.keyvault_id}/keys/${var.storage_key_name}"
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.image_registry_uami[0].principal_id
}

resource "azurerm_container_registry" "image_registry" {
  # checkov:skip=CKV_AZURE_164: Signing not an option for this resource at this stage
  # checkov:skip=CKV_AZURE_189: Public Access is actually required to use ACR tasks (!)
  # checkov:skip=CKV_AZURE_233: False positive, the zone redundancy is enabled if the location has more than one zone
  # checkov:skip=CKV_AZURE_237: Not required
  # checkov:skip=CKV_AZURE_167: Not required - not used.
  depends_on                    = [azurerm_role_assignment.tf_registry_keyvault_rbac]
  count                         = var.storage_account_id != null ? 1 : 0
  name                          = replace(module.naming_cicd.container_registry.name_unique, "-", "")
  location                      = module.region.location
  resource_group_name           = var.resource_group_name
  sku                           = "Premium"
  admin_enabled                 = false
  public_network_access_enabled = false
  anonymous_pull_enabled        = false
  zone_redundancy_enabled       = data.azurerm_location.location.zone_mappings > 1
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.image_registry_uami[0].id]
  }
  network_rule_bypass_option = "AzureServices"
  retention_policy = [
    {
      days    = 3
      enabled = true
    }
  ]
  quarantine_policy_enabled = true
  dynamic "encryption" {
    for_each = var.keyvault_enabled == true ? [1] : []
    content {
      enabled            = true
      key_vault_key_id   = "${var.keyvault_uri}keys/${var.storage_key_name}"
      identity_client_id = azurerm_user_assigned_identity.image_registry_uami[0].client_id
    }
  }
  georeplications {
    location                  = module.region.paired_location.location
    zone_redundancy_enabled   = length(data.azurerm_location.location_pair.zone_mappings) > 1
    regional_endpoint_enabled = true
    tags = merge(
      var.tags,
      {
        "description" = "Azure container registry used for cicd operations.",
        "component"   = "${var.name_prefix}"
    })
  }
  tags = merge(
    var.tags,
    {
      "description" = "Azure container registry used for cicd operations.",
      "component"   = "${var.name_prefix}"
  })
  lifecycle {
    ignore_changes = [ zone_redundancy_enabled ]
  }

}

resource "azurerm_role_assignment" "tf_umi_sto_rbac" {
  count                = var.paired_storage_account == false ? 1 : 0
  scope                = var.storage_account_id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = azurerm_user_assigned_identity.image_registry_uami[0].principal_id
}

resource "time_static" "start_date" {}

data "azurerm_storage_account_blob_container_sas" "saskey" {
  count   = var.storage_account_id != null ? 1 : 0
  connection_string = var.storage_primary_connection_string
  container_name    = "containers"
  https_only        = true

  start  = time_static.start_date.rfc3339
  expiry = timeadd(time_static.start_date.rfc3339, "${24*365*3}h")

  permissions {
    read   = true
    list   = true
    add    = false
    create = false
    write  = false
    delete = false
  }
}

resource "azurerm_container_registry_task" "imagebuilds" {
  for_each              = var.paired_storage_account == false ? local.all_dockers : {} 
  name                  = each.key
  container_registry_id = azurerm_container_registry.image_registry[0].id
  identity {
    type         = "SystemAssigned"
    identity_ids = [] #[azurerm_user_assigned_identity.image_registry_uami[0].id]
  }
  platform {
    os           = "Linux"
    architecture = "amd64"
  }
  docker_step {
    dockerfile_path      = "/Dockerfile"
    context_path         = azurerm_storage_blob.tarballs[each.key].url
    context_access_token = data.azurerm_storage_account_blob_container_sas.saskey[0].sas
    image_names          = ["${each.key}:{{.Run.ID}}"]
  }
  agent_setting {
    cpu = 2
  }
  base_image_trigger {
    name                        = "defaultBaseimageTriggerName"
    type                        = "Runtime"
    enabled                     = true
    update_trigger_payload_type = "Default"
  }
  timer_trigger {
    name     = "weeklyBuild"
    schedule = "0 1 * * Sun"
    enabled  = true
  }
}

resource "azurerm_role_assignment" "acr_task_rbac_push" {
  for_each              = azurerm_container_registry_task.imagebuilds
  scope                = azurerm_container_registry.image_registry[0].id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_container_registry_task.imagebuilds[each.key].identity[0].principal_id
}

resource "azurerm_container_registry_task_schedule_run_now" "runtasks" {
  depends_on = [ azurerm_role_assignment.acr_task_rbac_push ]
  for_each              = azurerm_container_registry_task.imagebuilds
  container_registry_task_id = azurerm_container_registry_task.imagebuilds[each.key].id
}

/*
resource "azurerm_monitor_diagnostic_setting" "image_registry" {
  name                         = "${azurerm_container_registry.image_registry.0.name}-logs"
  target_resource_id           = azurerm_container_registry.image_registry.id
  log_analytics_workspace_id   = var.log_analytics_workspace_resource_id
  enabled_log {
    category                   = "ContainerRegistryRepositoryEvents"
  }
  enabled_log {
    category                   = "ContainerRegistryLoginEvents"
  }
  metric {
    category                   = "AllMetrics"
  }

  count                        = var.container_registry_id != null && var.container_registry_id != "" ? 0 : 1
} 
*/
