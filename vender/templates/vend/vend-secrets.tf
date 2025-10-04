# Vend Secrets

# Pass secrets forwards for domain joining

data "azurerm_key_vault_secret" "joinusr" {
  count        = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  name         = "avd-join-uid"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

data "azurerm_key_vault_secret" "joinpwd" {
  count        = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  name         = "avd-join-pass"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

resource "azurerm_key_vault_secret" "joinusr" {
  provider = azurerm.subscription
  depends_on = [module.subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "ad-join-usr"
  value           = data.azurerm_key_vault_secret.joinusr[0].value
  content_type    = "User for ad join action"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "joinpwd" {
  provider = azurerm.subscription
  depends_on = [module.subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "ad-join-pwd"
  value           = data.azurerm_key_vault_secret.joinpwd[0].value
  content_type    = "User for ad join action"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "joinusr-paired" {
  provider = azurerm.paired_subscription
  depends_on = [module.paired_subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled && var.create_paired ? 1 : 0
  key_vault_id    = module.paired_subscription_resources[0].keyvault_id
  name            = "ad-join-usr"
  value           = data.azurerm_key_vault_secret.joinusr[0].value
  content_type    = "User for ad join action"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "joinpwd-paired" {
  provider = azurerm.paired_subscription
  depends_on = [module.paired_subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled && var.create_paired ? 1 : 0
  key_vault_id    = module.paired_subscription_resources[0].keyvault_id
  name            = "ad-join-pwd"
  value           = data.azurerm_key_vault_secret.joinpwd[0].value
  content_type    = "User for ad join action"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}


data "azurerm_log_analytics_workspace" "law" {
  provider = azurerm.man
  depends_on = [module.subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled ? 1 : 0

  name                = module.subscription_resources[0].log_analytics_workspace_name
  resource_group_name = module.subscription_resources[0].log_analytics_resource_group_name
}

data "azurerm_log_analytics_workspace" "law_paired" {
  provider = azurerm.man_pair
  depends_on = [module.paired_subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled && var.create_paired ? 1 : 0
  name                = module.paired_subscription_resources[0].log_analytics_workspace_name
  resource_group_name = module.paired_subscription_resources[0].log_analytics_resource_group_name
}

resource "azurerm_key_vault_secret" "law-id" {
  provider = azurerm.subscription
  depends_on = [module.subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "law-id"
  value           = data.azurerm_log_analytics_workspace.law[0].workspace_id
  content_type    = "Log Workspace id"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "law-name" {
  provider = azurerm.subscription
  depends_on = [module.subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "law-name"
  value           = data.azurerm_log_analytics_workspace.law[0].name
  content_type    = "Log Workspace name"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "law-key" {
  provider = azurerm.subscription
  depends_on = [module.subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled ? 1 : 0
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "law-secret"
  value           = data.azurerm_log_analytics_workspace.law[0].primary_shared_key
  content_type    = "Log Workspace key"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "law-id-paired" {
  provider = azurerm.paired_subscription
  depends_on = [module.paired_subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled && var.create_paired ? 1 : 0
  key_vault_id    = module.paired_subscription_resources[0].keyvault_id
  name            = "law-id"
  value           = data.azurerm_log_analytics_workspace.law_paired[0].workspace_id 
  content_type    = "Log Workspace id"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "law-name-paired" {
  provider = azurerm.paired_subscription
  depends_on = [module.paired_subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled && var.create_paired ? 1 : 0
  key_vault_id    = module.paired_subscription_resources[0].keyvault_id
  name            = "law-name"
  value           = data.azurerm_log_analytics_workspace.law_paired[0].name
  content_type    = "Log Workspace id"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "law-key-paired" {
  provider = azurerm.paired_subscription
  depends_on = [module.paired_subscription_resources]
  count           = var.no_resources == false && var.keyvault_enabled && var.create_paired ? 1 : 0
  key_vault_id    = module.paired_subscription_resources[0].keyvault_id
  name            = "law-secret"
  value           = data.azurerm_log_analytics_workspace.law_paired[0].primary_shared_key
  content_type    = "Log Workspace key"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}