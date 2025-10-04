terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.117.0"
    }
    bloxone = {
      source = "infobloxopen/bloxone"
      version = "1.4.1"
    }

  }
}
