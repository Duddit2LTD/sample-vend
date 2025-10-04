data "azurerm_subscription" "current" {}

module "region" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = var.location
}

module "naming_budget" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([lower(var.name_prefix), "budget"])
}

resource "terraform_data" "budget" {
  input = var.monthly_consumption 
  triggers_replace = [
    var.monthly_consumption
  ]
}

resource "time_static" "initial_date" {
  triggers = {
    month = formatdate("YYYY-MM",timestamp())
  }
}

resource "azurerm_consumption_budget_subscription" "budget" {
  name            = replace(module.naming_budget.custom_provider.name,"prov-","")
  subscription_id = data.azurerm_subscription.current.id

  amount     = var.monthly_consumption
  time_grain = "Monthly"

  time_period {
    start_date = "${formatdate("YYYY-MM","${time_static.initial_date.rfc3339}")}-01T00:00:00Z"
  }

  notification {
    enabled        = true
    threshold      = 75.0
    operator       = "GreaterThan"
    contact_groups = var.alert_group_id != null ? [var.alert_group_id] : []
    contact_roles = [
      "Owner",
    ]
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    contact_groups = var.alert_group_id != null ? [var.alert_group_id] : []
    contact_roles = [
      "Owner",
    ]
  }

  notification {
    enabled        = true
    threshold      = 90
    operator       = "GreaterThan"
    contact_groups = var.alert_group_id != null ? [var.alert_group_id] : []
    contact_roles = [
      "Owner",
    ]
  }

  notification {
    enabled        = false
    threshold      = 100.0
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_groups = var.alert_group_id != null ? [var.alert_group_id] : []
    contact_roles = [
      "Owner",
    ]
  }

  lifecycle {
    ignore_changes = [time_period, subscription_id ]
    replace_triggered_by = [terraform_data.budget, time_static.initial_date ]
  }

}
