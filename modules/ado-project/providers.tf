# Configure Terraform to set the required AzureRM provider
# version and features{} block.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azuredevops = {
      source = "microsoft/azuredevops"
      version = "~>1.4.0"
    }
  }
}
