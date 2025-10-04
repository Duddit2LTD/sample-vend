module "subscription" {
  source                           = "./modules/subscription"
  subscription_id                  = var.subscription_id
}

data azurerm_client_config "subscription" {
  provider = azurerm.subscription
}

module "subscription_budget" {
  count = var.BOOTSTRAP == false && var.paired_is_same_id == false ? 1 : 0
  source     = "./modules/subscription_budget"
  depends_on = [module.subscription, azurerm_monitor_action_group.primary_alerts]
  providers = {
    azurerm = azurem.subscription
  }
  monthly_consumption = var.subscription_budget
  alert_group_id      = azurerm_monitor_action_group.primary_alerts[0].id
  location            = var.location
  name_prefix         = local.workload_prefix
}

resource "azurerm_cost_anomaly_alert" "cost_anomaly_alert" {
  depends_on      = [module.subscription, azurerm_monitor_action_group.primary_alerts]
  count           = var.BOOTSTRAP == false && length(var.alert_emails) > 1 && var.paired_is_same_id == false ? 1 : 0
  provider        = azurerm.subscription
  name            = "subscription-costanomaly"
  display_name    = "Cost Anomaly Alerts for ${module.subscription.subscription_name}"
  email_subject   = "Cost Anomaly detected for subscription ${module.subscription.subscription_name}"
  email_addresses = [for x in var.alert_emails : x.value.email]
}

