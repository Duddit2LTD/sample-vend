# Configure Terraform to set the required AzureRM provider
# version and features{} block.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source                = "hashicorp/azurerm"
      version               = "~>3.117.0"
      configuration_aliases = [azurerm.subscription, azurerm.paired_subscription, azurerm.hub, azurerm.dns, azurerm.man]
    }
    azapi = {
      source  = "azure/azapi"
      version = "~>1.10.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~>2.47.0"
    }
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "~>1.4.0"
    }
  }
}

# Used to determine if running inside a build runner with MSI or not. 
variable "BUILDAGENT" {
  type    = bool
  default = false
}

data "azurerm_subscription" "current" {}

