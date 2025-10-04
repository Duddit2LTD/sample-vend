terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.117.0"
      configuration_aliases = [azurerm.paired_subscription ]
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~>2.47.0"
    }    
    azapi = {
      source  = "azure/azapi"
      version = "~>1.10.0"
    }
  }
}