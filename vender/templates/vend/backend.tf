terraform {
  backend "azurerm" {
    use_azuread_auth     = true

    # Developers should enable these settings to run plans / develop locally.

    # subscription_id      = ""
    # resource_group_name  = ""
    # storage_account_name = ""
    # container_name       = ""
    # key                  = ""

  }
}
