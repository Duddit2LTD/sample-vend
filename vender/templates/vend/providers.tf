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
      source  = "microsoft/azuredevops"
      version = "~>1.4.0"
    }
    # infoblox = {
    #   source  = "infobloxopen/infoblox"
    #   version = "2.6.0"
    # }
    bloxone = {
      source = "infobloxopen/bloxone"
      version = "1.4.1"
    }
    polaris = {
      source  = "rubrikinc/polaris"
      version = "1.1.0-beta.2"
    }
  }
}

# Used to determine if running inside a build runner with MSI or not. 
variable "BUILDAGENT" {
  type    = bool
  default = false
}

provider "azuread" {
  use_cli = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi = var.BOOTSTRAP ? false : var.BUILDAGENT
}

data "external" "azdo_token" {
  count = var.ADO_PAT != null || var.BUILDAGENT ? 0 : 1
  program = [
    "az", "account", "get-access-token",
    "--resource", "499b84ac-1321-427f-aa17-267ca6975798", # Azure DevOps
    "--query", "{accessToken:accessToken}",
    "-o", "json"
  ]
}

data "http" "msi_token" {
  count = var.ADO_PAT == null && var.BOOTSTRAP == false && var.BUILDAGENT ? 1 : 0
  url   = "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=499b84ac-1321-427f-aa17-267ca6975798"
  request_headers = {
    Accept   = "application/json"
    Metadata = "true"
  }
}

locals {
  adopat        = var.ADO_PAT != null ? var.ADO_PAT : var.BOOTSTRAP == false && var.BUILDAGENT ? jsondecode(data.http.msi_token[0].response_body).access_token : data.external.azdo_token[0].result.accessToken
  adoprojecturl = "https://dev.azure.com/${trim(basename(var.ADO_URL), "/")}/${coalesce(var.ado_target_project_name, var.ADO_PROJECT)}"
}

provider "azuredevops" {
  org_service_url       = var.ADO_URL
  personal_access_token = local.adopat
  use_msi               = var.BOOTSTRAP ? false : var.ADO_PAT == null
}

provider "azapi" {
  use_cli = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi = var.BOOTSTRAP ? false : var.BUILDAGENT
}

# Define the azurerm provider configurations

provider "azurerm" {
  subscription_id     = local.core_data.connectivity[var.location].subscription_id
  use_cli             = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi             = var.BOOTSTRAP ? false : var.BUILDAGENT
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
  use_cli             = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi             = var.BOOTSTRAP ? false : var.BUILDAGENT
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
  alias               = "hub"
  subscription_id     = local.core_data.connectivity[var.location].subscription_id
  use_cli             = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi             = var.BOOTSTRAP ? false : var.BUILDAGENT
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
  alias               = "hub_pair"
  subscription_id     = local.core_data.connectivity[module.region.paired_location.location_cli].subscription_id
  use_cli             = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi             = var.BOOTSTRAP ? false : var.BUILDAGENT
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
  alias               = "man"
  subscription_id     = local.core_data.management.logging[var.location].subscription_id
  use_cli             = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi             = var.BOOTSTRAP ? false : var.BUILDAGENT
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
  alias               = "man_pair"
  subscription_id     = local.core_data.management.logging[module.region.paired_location.location_cli].subscription_id
  use_cli             = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi             = var.BOOTSTRAP ? false : var.BUILDAGENT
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
  alias                      = "subscription"
  subscription_id            = var.no_resources ? local.core_data.dns.subscription_id : coalesce(module.subscription[0].subscription_id != "" && module.subscription[0].subscription_id != null ? module.subscription[0].subscription_id : null, local.core_data.dns.subscription_id)
  use_cli                    = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi                    = var.BOOTSTRAP ? false : var.BUILDAGENT
  storage_use_azuread        = true
  skip_provider_registration = true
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
    storage {
      data_plane_available = false
    }
  }
}

provider "azurerm" {
  alias                      = "paired_subscription"
  subscription_id            = var.no_resources == false && var.create_paired ? module.paired_subscription[0].subscription_id : local.core_data.dns.subscription_id
  use_cli                    = var.BOOTSTRAP || var.BUILDAGENT == false
  use_msi                    = var.BOOTSTRAP ? false : var.BUILDAGENT
  storage_use_azuread        = true
  skip_provider_registration = true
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
    storage {
      data_plane_available = false
    }
  }
}


# *************************************************************************************************************
# *************************************************************************************************************
# *************** NEW BLOXONE BLOCKS (INFOBLOX REPLACEMENT) *************************************************************************
# *************************************************************************************************************
# https://registry.terraform.io/providers/infobloxopen/bloxone/latest/docs

data "azurerm_key_vault_secret" "infoblox_bloxoneAPIKey" {
  name         = "bloxoneAPIKey"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

provider "bloxone" {
  csp_url = "https://csp.infoblox.com"
  api_key = data.azurerm_key_vault_secret.infoblox_bloxoneAPIKey.value
}

# ***************** Old INFOBLOX Blocks *********************************************************************

/* data "azurerm_key_vault_secret" "infobloxuser" {
  name         = "infoblox-uid"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

data "azurerm_key_vault_secret" "infobloxkey" {
  name         = "infoblox-pwd"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

provider "infoblox" {
  server   = "infoblox.freshfieldsbruckhaus.com"
  username = data.azurerm_key_vault_secret.infobloxuser.value
  password = data.azurerm_key_vault_secret.infobloxkey.value
}  */

# User credentials are provided by secure environment variables taken from ADO library global settings or provided in a specific credential file
# https://registry.terraform.io/providers/rubrikinc/polaris/latest/docs

# Note: https://freshfields.my.rubrik.com is required to be whitelisted for control plane activities.

provider "polaris" {
 credentials = var.BUILDAGENT == true ? data.azurerm_key_vault_secret.rubrik[0].value : "C:/Users/iclark/rubrik.json"  
 token_cache = false
}

data "azuread_client_config" "current" {}
data "azurerm_client_config" "current" {}
