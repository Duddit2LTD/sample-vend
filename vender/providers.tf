# Configure Terraform to set the required AzureRM provider
# version and features{} block.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = "~>1.10.0"
    }
    azuredevops = {
      source = "microsoft/azuredevops"
      version = "~>1.4.0"
    } 
  }
}

variable "BUILDAGENT" {
  type = bool
  default = false
}

data external azdo_token {
  count = var.ADO_PAT != null || var.BUILDAGENT ? 0 : 1
  program                      = [
    "az", "account", "get-access-token", 
    "--resource", "499b84ac-1321-427f-aa17-267ca6975798", # Azure DevOps
    "--query","{accessToken:accessToken}",
    "-o","json"
  ]
}

locals {
  adopat = var.ADO_PAT != null || var.BUILDAGENT ? var.ADO_PAT : data.external.azdo_token[0].result.accessToken
}

provider "azapi" {
  use_cli = var.BUILDAGENT==false
  use_msi = var.BUILDAGENT
}

provider "azuredevops" {
  org_service_url = var.ADO_URL
  personal_access_token = local.adopat
  use_msi = var.BUILDAGENT ? true : false
}
