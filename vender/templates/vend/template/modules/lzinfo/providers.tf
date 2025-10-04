# Configure Terraform to set the required AzureRM provider
# version and features{} block.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.117.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~>2.49.0"
    }
    azapi = {
      source = "Azure/azapi"
      version = "1.13.1"
    }
    tls = {
      source = "hashicorp/tls"
      version = "4.0.5"
    }
    random = {
      source = "hashicorp/random"
      version = "3.6.1"
    }
  }
}


