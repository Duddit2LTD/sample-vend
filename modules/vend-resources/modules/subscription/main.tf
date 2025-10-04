# Stub module to represent the vended or pre-existing subscription

locals {
  subscription_id = var.subscription_id
  subscription_display_name = data.azurerm_subscription.this.display_name
}

data "azurerm_subscription" "this" {
  subscription_id = var.subscription_id
}
