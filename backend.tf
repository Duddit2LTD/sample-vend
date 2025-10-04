terraform {
  backend "azurerm" {
    use_azuread_auth     = true

    # Developers should enable these settings to support planning against real workloads locally
    # or remove the backend to develop offline.

    subscription_id      = "3deaf0ca-5049-4244-9c36-d0ed6ce50924"
    resource_group_name  = "fbd-p-eun-cicd-cicd-rg"
    storage_account_name = "euncicdcicdstibko"
    container_name       = "cicd"
    key                  = "cicd.terraform.tfstate"

  }
}
