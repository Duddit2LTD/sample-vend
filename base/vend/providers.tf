# Configure Terraform to set the required AzureRM provider
# version and features{} block.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>3.117.0"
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
      source = "microsoft/azuredevops"
      version = "~>1.4.0"
    }
  }
}

# Used to determine if running inside a build runner with MSI or not. 
variable "BUILDAGENT" {
  type = bool
  default = false
}

provider "azuread" {}

data external azdo_token {
  count = var.ADO_PAT != null ? 0 : 1
  program                      = [
    "az", "account", "get-access-token", 
    "--resource", "499b84ac-1321-427f-aa17-267ca6975798", # Azure DevOps
    "--query","{accessToken:accessToken}",
    "-o","json"
  ]
}

provider "azuredevops" {
  org_service_url = var.ADO_URL
  personal_access_token = var.ADO_PAT != null ? var.ADO_PAT : data.external.azdo_token[0].result.accessToken
}

provider "azapi" {
  use_cli = var.BUILDAGENT==false
  use_msi = var.BUILDAGENT
}

# Define the azurerm provider configurations

provider "azurerm" {
  subscription_id     = local.core_data.dns.subscription_id
  use_cli             = var.BUILDAGENT==false
  use_msi             = var.BUILDAGENT
  storage_use_azuread = true
  features {
    api_management {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted         = true
    }
    app_configuration {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted         = true
    }
    application_insights {
      disable_generated_rule = false
    }
    cognitive_account {
      purge_soft_delete_on_destroy = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
    log_analytics_workspace {
      permanently_delete_on_destroy = false
    }
    managed_disk {
      expand_without_downtime = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    template_deployment {
      delete_nested_items_during_deletion = true
    }
    virtual_machine {
      delete_os_disk_on_deletion     = true
      graceful_shutdown              = false
      skip_shutdown_and_force_delete = false
    }
    virtual_machine_scale_set {
      force_delete                  = false
      roll_instances_when_required  = true
      scale_to_zero_before_deletion = true
    }
  }
}

provider "azurerm" {
  alias               = "dns"
  subscription_id     = local.core_data.dns.subscription_id
  use_cli             = var.BUILDAGENT==false
  use_msi             = var.BUILDAGENT
  storage_use_azuread = true
  features {
    api_management {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted         = true
    }
    app_configuration {
      purge_soft_delete_on_destroy = false
      recover_soft_deleted         = true
    }
    application_insights {
      disable_generated_rule = false
    }
    cognitive_account {
      purge_soft_delete_on_destroy = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
    log_analytics_workspace {
      permanently_delete_on_destroy = false
    }
    managed_disk {
      expand_without_downtime = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    template_deployment {
      delete_nested_items_during_deletion = true
    }
    virtual_machine {
      delete_os_disk_on_deletion     = true
      graceful_shutdown              = false
      skip_shutdown_and_force_delete = false
    }
    virtual_machine_scale_set {
      force_delete                  = false
      roll_instances_when_required  = true
      scale_to_zero_before_deletion = true
    }
  }
}
