terraform {
  backend "azurerm" {
    use_azuread_auth     = true

    # Developers should enable these settings to support planning against real workloads locally
    # or remove the backend to develop offline.

    # subscription_id      = ""
    # resource_group_name  = ""
    # storage_account_name = ""
    # container_name       = ""
    # key                  = ""

  }
}
