# Billing Scope id's and other variables
data "azurerm_billing_mca_account_scope" "data" {
  count                = var.subscription_id == "" && var.billing_profile_name != "" && var.invoice_section_name != "" ? 1 : 0
  billing_account_name = var.billing_account_name
  billing_profile_name = var.billing_profile_name
  invoice_section_name = var.invoice_section_name
}

data "azurerm_billing_enrollment_account_scope" "data" {
  count                   = var.subscription_id == "" && var.enrollment_account_name != "" ? 1 : 0
  billing_account_name    = var.billing_account_name
  enrollment_account_name = var.enrollment_account_name
}

data "azurerm_billing_mpa_account_scope" "data" {
  count                = var.subscription_id == "" && var.customer_name != "" ? 1 : 0
  billing_account_name = var.billing_account_name
  customer_name        = var.customer_name
}

locals {
  # subscription_id_alias is the id of the newly created subscription, if it exists.
  subscription_id_alias = try(split("/", azurerm_subscription.this[0].subscription_id)[length(split("/", azurerm_subscription.this[0].subscription_id)) - 1], null)

  # subscription_id is the id of the newly created subscription, or the id supplied by var.subscription_id.
  subscription_id = coalesce(local.subscription_id_alias, var.subscription_id)

  # Determine the billing info from the various options
  billing_scope_info = try(data.azurerm_billing_mca_account_scope.data[0].id, try(data.azurerm_billing_enrollment_account_scope.data[0].id, try(data.azurerm_billing_mpa_account_scope.data[0].id, "")))

  subscription_display_name = try(azurerm_subscription.this[0].subscription_name, data.azurerm_subscription.this[0].display_name)

  base_providers = [
    "Microsoft.Advisor",
    "Microsoft.Authorization",
    "Microsoft.Billing",
    "Microsoft.Capacity",
    "Microsoft.Compute",
    "Microsoft.Consumption",
    "Microsoft.CostManagement",
    "Microsoft.DataProtection",
    "Microsoft.Features",
    "Microsoft.Insights",
    "Microsoft.ManagedIdentity",
    "Microsoft.Management",
    "Microsoft.ManagedServices",
    "Microsoft.Network",
    "Microsoft.OperationalInsights",
    "Microsoft.PolicyInsights",
    "Microsoft.Portal",
    "Microsoft.RecoveryServices",
    "Microsoft.ResourceGraph",
    "Microsoft.ResourceHealth",
    "Microsoft.ResourceNotifications",
    "Microsoft.Resources",
    "Microsoft.SerialConsole",
    "Microsoft.Security",
    "Microsoft.SecurityInsights",
    "Microsoft.Storage",
    "microsoft.support",
    "Microsoft.KeyVault"
  ]
}

data "azurerm_subscription" "this" {
  count           = var.subscription_id != "" ? 1 : 0
  subscription_id = var.subscription_id
}

# The azurerm_subscription resource represents the subscription alias that is being created.
resource "azurerm_subscription" "this" {
  count             = var.subscription_id == "" ? 1 : 0
  subscription_name = var.subscription_display_name
  alias             = var.subscription_alias_name
  billing_scope_id  = local.billing_scope_info
  workload          = var.subscription_workload
  tags = var.subscription_tags
  provisioner "local-exec" {
    when        = destroy
    command     = "az account list --refresh ; az account set --subscription ${self.subscription_id} ; az resource list --query [*].id --output tsv | while read -r id; do az resource delete --ids $id; done ; az group list --query [*].name --output tsv | while read -r id ; do az group delete --resource-group $id --yes; done"
    on_failure  = continue
  }  
  timeouts {
    create = "60m"
    update = "60m"
    delete = "60m"
  }
}

# Dump the deleted subscription intot the decomissioned mg
resource "null_resource" "this" {
  count      = var.decomission_management_group_id != "" && var.subscription_id == "" ? 1 : 0
  depends_on = [azurerm_subscription.this]
  triggers = {
    decomgroup = var.decomission_management_group_id
    subid      = local.subscription_id
  }
  provisioner "local-exec" {
    when        = destroy
    command     = "az account list --refresh"
    on_failure  = continue
  }    
  provisioner "local-exec" {
    when       = destroy
    on_failure = continue
    command    = "az account management-group subscription add --name ${self.triggers.decomgroup} --subscription ${self.triggers.subid}"
  }
}

# This resource ensures that we can manage the management group for the subscription
# throughout its lifecycle.
resource "azapi_resource" "subscription_mg_association" {
  depends_on = [azurerm_subscription.this, null_resource.this]
  count      = var.subscription_management_group_id != "" ? 1 : 0
  type       = "Microsoft.Management/managementGroups/subscriptions@2021-04-01"
  name       = local.subscription_id
  parent_id  = "/providers/Microsoft.Management/managementGroups/${var.subscription_management_group_id}"
}

resource "azapi_resource_action" "base_features" {
  depends_on = [azurerm_subscription.this]
  for_each   = toset(local.base_providers)
  type        = "Microsoft.Resources/providers@2021-04-01"
  resource_id = "/subscriptions/${local.subscription_id}/providers/${each.key}"
  action      = "register"
  method      = "POST"
}

resource "azapi_resource_action" "encryptathost_feature" {
  depends_on = [azurerm_subscription.this, azapi_resource_action.base_features]
  type        = "Microsoft.Compute/features@2021-07-01"
  resource_id = "/subscriptions/${local.subscription_id}/providers/Microsoft.Features/providers/Microsoft.Compute/features/EncryptionAtHost"
  action      = "register"
  method      = "POST"
}
