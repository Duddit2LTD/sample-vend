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
      source  = "Azure/azapi"
      version = "1.13.1"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "4.0.5"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.6.1"
    }
  }
}

# Used to determine if running inside a build runner with MSI or not. 
variable "BUILDAGENT" {
  type    = bool
  default = false
}

# Define the azapi provider configuration
provider "azapi" {
  subscription_id                   = var.SUBSCRIPTION_ID
  use_cli                           = var.BUILDAGENT == false
  use_msi                           = var.BUILDAGENT
  enable_hcl_output_for_data_source = true
}

# Define the azure ad provider configuration
provider "azuread" {
  use_cli = var.BUILDAGENT == false
  use_msi = var.BUILDAGENT
}

# Define the azurerm provider configurations

provider "azurerm" {
  subscription_id     = var.SUBSCRIPTION_ID
  use_cli             = var.BUILDAGENT == false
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
