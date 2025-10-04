module "naming_core" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([local.workload_prefix, "core"])
}

resource "azurerm_resource_group" "core" {
  depends_on = [module.subscription]
  provider   = azurerm.subscription
  name       = module.naming_core.resource_group.name
  location   = var.location
  tags = merge(
    local.tags,
    {
      "description" = "Core components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}

module "keyvault" {
  count      = var.keyvault_enabled ? 1 : 0
  source     = "./modules/keyvault"
  depends_on = [module.subscription, azurerm_resource_group.core]
  providers = {
    azurerm = azurerm.subscription
  }
  BOOTSTRAP           = var.BOOTSTRAP
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  name_prefix         = local.workload_short_prefix #lower(join("-", compact(["${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type,"p")}",module.region.location_short])))
  tags                = local.tags
  sku                 = var.keyvault_sku
  rsv_enabled         = var.create_rsv_backup || var.create_rsv_asr
}

module "diagstorage" {
  count      = var.network_watcher_enabled ? 1 : 0
  source     = "./modules/diagstorage"
  depends_on = [module.subscription, module.keyvault]
  providers = {
    azurerm = azurerm.subscription
  }
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  name_prefix         = local.workload_short_prefix
  tags                = local.tags
  keyvault_enabled    = var.keyvault_enabled
  keyvault_id         = var.keyvault_enabled ? module.keyvault[0].keyvault_id : null
  keyvault_uri        = var.keyvault_enabled ? module.keyvault[0].keyvault_uri : null
  storage_key_name    = var.keyvault_enabled ? module.keyvault[0].storage_key_name : null
}

# Chicken and Egg items, cmk for storage requires kv, amd netflow needs diag storage, but in advance of network, so peps get added here.

resource "azurerm_private_endpoint" "diagstorage-pep" {
  count               = var.virtual_network_enabled && var.network_watcher_enabled ? 1 : 0
  provider            = azurerm.subscription
  name                = "${module.diagstorage[0].storage_account_name}-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  subnet_id           = module.network[0].spoke_plink_subnet_id

  private_service_connection {
    name                           = "${module.diagstorage[0].storage_account_name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = module.diagstorage[0].storage_account_id
    subresource_names              = ["blob"]
  }
  dynamic "private_dns_zone_group" {
    for_each = [for k, v in var.elz.dns.zones : v if k == "privatelink.blob.core.windows.net"]
    content {
      name                 = "default"
      private_dns_zone_ids = [private_dns_zone_group.value]
    }
  }
  tags = merge(
    local.tags,
    {
      "description" = "Core components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}

resource "azurerm_private_endpoint" "keyvault-pep" {
  count               = var.virtual_network_enabled && var.keyvault_enabled ? 1 : 0
  provider            = azurerm.subscription
  name                = "${module.keyvault[0].keyvault_name}-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  subnet_id           = module.network[0].spoke_plink_subnet_id

  private_service_connection {
    name                           = "${module.keyvault[0].keyvault_name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = module.keyvault[0].keyvault_id
    subresource_names              = ["vault"]
  }
  dynamic "private_dns_zone_group" {
    for_each = [for k, v in var.elz.dns.zones : v if k == "privatelink.vaultcore.azure.net"]
    content {
      name                 = "default"
      private_dns_zone_ids = [private_dns_zone_group.value]
    }
  }
  tags = merge(
    local.tags,
    {
      "description" = "Core components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}

module "diskencryptionset" {
  count      = var.keyvault_enabled && var.des_enabled ? 1 : 0
  source     = "./modules/diskencryptionset"
  depends_on = [azurerm_private_endpoint.keyvault-pep]
  providers = {
    azurerm = azurerm.subscription
  }
  location            = var.location
  resource_group_name = azurerm_resource_group.core.name
  name_prefix         = local.workload_short_prefix
  vault_uri           = module.keyvault[0].keyvault_uri
  keyvault_id         = module.keyvault[0].keyvault_id
  tags                = local.tags
}

data "azurerm_role_definition" "ownerrole" {
  name = "Owner"
}

resource "azurerm_monitor_action_group" "primary_alerts" {
  count               = var.BOOTSTRAP == false && var.paired_is_same_id == false ? 1 : 0
  provider            = azurerm.subscription
  name                = module.naming_core.monitor_action_group.name
  resource_group_name = azurerm_resource_group.core.name
  short_name          = "mag-opsowner"
  arm_role_receiver {
    name                    = "Owner"
    role_id                 = split("/", data.azurerm_role_definition.ownerrole.role_definition_id)[length(split("/", data.azurerm_role_definition.ownerrole.role_definition_id)) - 1]
    use_common_alert_schema = true
  }
  dynamic "email_receiver" {
    for_each = var.alert_emails
    iterator = v
    content {
      name                    = v.value.name
      email_address           = v.value.email
      use_common_alert_schema = v.value.use_common_schema
    }
  }
  dynamic "webhook_receiver" {
    for_each = var.alert_webhooks
    iterator = v
    content {
      name                    = v.value.name
      service_uri             = v.value.alert_webhooks
      use_common_alert_schema = v.value.use_common_schema
    }
  }
  tags = merge(
    local.tags,
    {
      "description" = "Core components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}

resource "azurerm_monitor_activity_log_alert" "core_servicehealth_alert" {
  count               = var.BOOTSTRAP == false && var.paired_is_same_id == false ? 1 : 0
  provider            = azurerm.subscription
  name                = "${local.subscription_name}-servicehealth"
  resource_group_name = azurerm_resource_group.core.name
  scopes              = [module.subscription.subscription_resource_id]
  description         = "Default Service Health Alerts for subscription"
  enabled             = true
  location            = "global"

  criteria {
    category = "ServiceHealth"
    service_health {
      events = ["Incident", "Maintenance", "ActionRequired", "Security"]
    }
  }
  action {
    action_group_id = azurerm_monitor_action_group.primary_alerts[0].id
  }
  tags = merge(
    local.tags,
    {
      "description" = "Core components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}

resource "azurerm_monitor_activity_log_alert" "core_resourcehealth_alert" {
  count               = var.BOOTSTRAP == false && var.paired_is_same_id == false ? 1 : 0
  provider            = azurerm.subscription
  name                = "${local.subscription_name}-resourcehealth"
  resource_group_name = azurerm_resource_group.core.name
  scopes              = [module.subscription.subscription_resource_id]
  description         = "Default Resource Health Alerts for subscription"
  enabled             = true
  location            = "global"

  criteria {
    category = "ResourceHealth"
    resource_health {
      current  = ["Degraded", "Unavailable", "Unknown"]
      previous = ["Available"]
      reason   = ["PlatformInitiated"]
    }
  }

  action {
    action_group_id = azurerm_monitor_action_group.primary_alerts[0].id
  }
  tags = merge(
    local.tags,
    {
      "description" = "Core components for ${local.workload_prefix}",
      "component"   = "${local.workload_prefix}"
  })
}
