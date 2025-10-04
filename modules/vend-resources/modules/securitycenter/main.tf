data "azurerm_subscription" "current" {}

resource "azurerm_security_center_contact" "sc_contacts" {
  name                = var.sccontact
  email               = var.scemail
  phone               = var.sctelephone
  alert_notifications = true
  alerts_to_admins    = true
}

// Use Azapi because a policy suite can cause an TF to generate an import error
// We want the settings we dictate on top of any policy suite that may have created settings

resource "azapi_update_resource" "appsecurity_setting" {
  type      = "Microsoft.Security/settings@2022-05-01"
  name      = "MCAS"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    kind = "DataExportSettings"
    properties = {
      enabled = var.enableappsecurity
    }
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "defenderatp_setting" {
  depends_on = [azapi_update_resource.appsecurity_setting]
  type       = "Microsoft.Security/settings@2022-05-01"
  name       = "WDATP"
  parent_id  = data.azurerm_subscription.current.id
  body = jsonencode({
    kind = "DataExportSettings"
    properties = {
      enabled = var.enabledefenderatp
    }
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sentinel_setting" {
  depends_on = [azapi_update_resource.defenderatp_setting]
  type       = "Microsoft.Security/settings@2022-05-01"
  name       = "SENTINEL"
  parent_id  = data.azurerm_subscription.current.id
  body = jsonencode({
    kind = "AlertSyncSettings"
    properties = {
      enabled = var.enablesentinel
    }
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azurerm_subscription_policy_assignment" "mcsb_assignment" {
  name                 = "mcsb"
  display_name         = "Microsoft Cloud Security Benchmark"
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8"
  subscription_id      = data.azurerm_subscription.current.id
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [subscription_id]
  }
}

resource "azapi_update_resource" "sc_pricing_arm" {
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "Arm"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.arm_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_cloudposture" {
  #depends_on = [ azapi_update_resource.sc_pricing_arm ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "CloudPosture"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.cloudposture_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_virtualmachines" {
  depends_on = [ azapi_update_resource.sc_pricing_cloudposture ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "VirtualMachines"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.virtualmachine_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_storageaccounts" {
  depends_on = [ azapi_update_resource.sc_pricing_virtualmachines ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "StorageAccounts"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.storage_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

# Removed due to plan issues

#resource "azapi_update_resource" "sc_pricing_api" {
#  depends_on = [ azapi_update_resource.sc_pricing_storageaccounts ]
#  type      = "Microsoft.Security/pricings@2023-01-01"
#  name      = "Api"
#  parent_id = data.azurerm_subscription.current.id
#  body = jsonencode({
#    properties = var.api_plan
#  })
#  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
#  lifecycle {
#    ignore_changes = [parent_id]
#  }
#}

resource "azapi_update_resource" "sc_pricing_appservices" {
  depends_on = [ azapi_update_resource.sc_pricing_storageaccounts ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "AppServices"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.appservices_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_containers" {
  depends_on = [ azapi_update_resource.sc_pricing_appservices ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "Containers"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.containers_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_keyvaults" {
  depends_on = [ azapi_update_resource.sc_pricing_containers ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "KeyVaults"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.keyvault_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_sqlservers" {
  depends_on = [ azapi_update_resource.sc_pricing_keyvaults ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "SqlServers"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.sqlserver_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_sqlservervms" {
  depends_on = [ azapi_update_resource.sc_pricing_sqlservers ]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "SqlServerVirtualMachines"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.sqlservervm_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_dns" {
  depends_on = [ azapi_update_resource.sc_pricing_sqlservervms]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "Dns"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.dns_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_opensourcedb" {
  depends_on = [ azapi_update_resource.sc_pricing_dns]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "OpenSourceRelationalDatabases"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.opensourcedb_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

resource "azapi_update_resource" "sc_pricing_cosmosdb" {
  depends_on = [ azapi_update_resource.sc_pricing_opensourcedb]
  type      = "Microsoft.Security/pricings@2023-01-01"
  name      = "CosmosDbs"
  parent_id = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = var.opensourcedb_plan
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}

/*
resource "azapi_update_resource" "setting_agentless_vm" {
  depends_on = [azapi_update_resource.sc_pricing_cosmosdb]
  type       = "Microsoft.Security/vmScanners@2022-03-01-preview"
  name       = "default"
  parent_id  = data.azurerm_subscription.current.id
  body = jsonencode({
    properties = {
      scanningMode = "Default"
    }
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [parent_id]
  }
}
*/


resource "azurerm_security_center_workspace" "sc_workspace" {
  scope        = data.azurerm_subscription.current.id
  workspace_id = var.log_analytics_workspace_id
}


data "local_file" "AMADCRForSec" {
  filename = "${path.module}/policies/DeployAMADCRForSecurityEventsCollection.json"
}

resource "azurerm_policy_definition" "AMADCRForSec" {
  name         = "DeployDCRForSecurityEvents"
  display_name = "Deploy Data Collection Rule and Associations for Security Events collection for existing Virtual Machines"
  description  = "This policy definition ensures that all existing Windows Machines are associated to a new Data Collection Rule to collect Security Events into a specific Log Analytics workspace"
  policy_type  = "Custom"
  mode         = "Indexed"
  metadata = jsonencode(
    {
      "category" : "Security Center"
    }
  )
  policy_rule = jsonencode(jsondecode(data.local_file.AMADCRForSec.content).policyRule)
  parameters  = jsonencode(jsondecode(data.local_file.AMADCRForSec.content).parameters)
  lifecycle {
    ignore_changes       = [policy_rule, parameters]
    #replace_triggered_by = [data.local_file.AMADCRForSec.content_md5]
  }
}

/*
data "local_file" "AMADCRForSecVMA" {
  filename = "${path.module}/policies/DeployAMADCRForSecurityEventsCollectionVMAssociation.json"
}

resource "azurerm_policy_definition" "AMADCRForSecVMA" {
  name         = "DeployDCRAssociationForSecurityEvents"
  display_name = "Deploy Data Collection Rule Association for Security Events collection for new Virtual Machines"
  description  = "This policy definition ensures that all new Windows Machines are associated to the existing Data Collection Rule to collect Security Events into a specific Log Analytics workspace"
  policy_type  = "Custom"
  mode         = "Indexed"
  metadata = jsonencode(
    {
      "category" : "Security Center"
    }
  )
  policy_rule = jsonencode(jsondecode(data.local_file.AMADCRForSecVMA.content).policyRule)
  parameters  = jsonencode(jsondecode(data.local_file.AMADCRForSecVMA.content).parameters)
  lifecycle {
    ignore_changes       = [policy_rule, parameters]
    replace_triggered_by = [data.local_file.AMADCRForSecVMA.content_md5]
  }
}
*/

#        "policySetName": "DeployAMADCRForSecurityEvents",
#        "policySetDisplayName": "Configure Data Collection Rule for Security Events collection",
#        "policySetDescription": "This policy initiative ensures that all Windows Machines are associated to a Data Collection Rule to collect Security Events into a specific Log Analytics workspace"



resource "azurerm_subscription_policy_assignment" "monitor_auto_provisioning" {
  count                = var.autoprovision ? 1 : 0
  name                 = "Custom Defender for Cloud provisioning Azure Monitor agent"
  display_name         = "Custom Defender for Cloud provisioning Azure Monitor agent"
  description          = "This policy assignment was automatically created by Microsoft Defender for Cloud for agent installation as configured in Defender for Cloud auto provisioning."
  policy_definition_id = "/providers/microsoft.authorization/policysetdefinitions/500ab3a2-f1bd-4a5a-8e47-3e09d9a294c3"
  subscription_id      = data.azurerm_subscription.current.id
  identity {
    type = "SystemAssigned"
  }
  location = var.location
  parameters = jsonencode({
    userWorkspaceResourceId = { value = var.log_analytics_resource_id }
    workspaceRegion         = { value = var.log_analytics_workspace_region }
  })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [subscription_id]
  }
}

resource "azurerm_role_assignment" "monitor_auto_provisioning_rbac_resadmin" {
  count                = var.autoprovision ? 1 : 0
  depends_on           = [azurerm_subscription_policy_assignment.monitor_auto_provisioning]
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Azure Connected Machine Resource Administrator"
  principal_id         = azurerm_subscription_policy_assignment.monitor_auto_provisioning[0].identity[0].principal_id
  lifecycle {
    ignore_changes = [
      role_definition_id,
      scope
    ]
  }
}

resource "azurerm_role_assignment" "monitor_auto_provisioning_rbac_vmcontrib" {
  count                = var.autoprovision ? 1 : 0
  depends_on           = [azurerm_subscription_policy_assignment.monitor_auto_provisioning]
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Virtual Machine Contributor"
  principal_id         = azurerm_subscription_policy_assignment.monitor_auto_provisioning[0].identity[0].principal_id
  lifecycle {
    ignore_changes = [
      role_definition_id,
      scope
    ]
  }
}

data "azurerm_policy_set_definition" "monitor_auto_provisioning" {
  name = "500ab3a2-f1bd-4a5a-8e47-3e09d9a294c3"
}

/*
module "remediate" {
  depends_on = [ data.azurerm_policy_set_definition.monitor_auto_provisioning ]
  #for_each            = try(data.azurerm_policy_set_definition.monitor_auto_provisioning.policy_definition_reference,tomap({}))
  count = length(data.azurerm_policy_set_definition.monitor_auto_provisioning.policy_definition_reference)
  name                = basename(data.azurerm_policy_set_definition.monitor_auto_provisioning.policy_definition_reference[count.index].reference_id)
  source              = "./remediate"
  initiative_id       = data.azurerm_policy_set_definition.monitor_auto_provisioning.id
  policy_reference_id = data.azurerm_policy_set_definition.monitor_auto_provisioning.policy_definition_reference[count.index].reference_id
  subscription_id     = data.azurerm_subscription.current.id
}
*/

/*
resource "azurerm_subscription_policy_remediation" "monitor_auto_provisioning_remediation" {
  for_each                       = var.autoprovision ? { for i in data.azurerm_policy_set_definition.monitor_auto_provisioning[0].policy_definition_reference : basename(i.reference_id) => i } : {}
  name                           = "${lower(azurerm_subscription_policy_assignment.monitor_auto_provisioning[0].name)}-remediation"
  subscription_id                = data.azurerm_subscription.current.id
  policy_assignment_id           = azurerm_subscription_policy_assignment.monitor_auto_provisioning[0].id
  policy_definition_reference_id = each.key
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [subscription_id]
  }
}
*/

resource "azurerm_subscription_policy_assignment" "va_auto_provisioning" {
  count                = var.autoprovision ? 1 : 0
  name                 = "mdc-va-autoprovisioning"
  display_name         = "Configure machines to receive a vulnerability assessment provider"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/13ce0167-8ca6-4048-8e6b-f996402e3c1b"
  subscription_id      = data.azurerm_subscription.current.id
  identity {
    type = "SystemAssigned"
  }
  location   = var.location
  parameters = jsonencode({ vaType = { value = "default" } })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [subscription_id]
  }
}

resource "azurerm_role_assignment" "va_auto_provisioning_rbac" {
  count                = var.autoprovision ? 1 : 0
  depends_on           = [azurerm_subscription_policy_assignment.va_auto_provisioning]
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Security Admin"
  principal_id         = azurerm_subscription_policy_assignment.va_auto_provisioning[0].identity[0].principal_id
  lifecycle {
    ignore_changes = [
      role_definition_id,
      scope
    ]
  }
}

resource "azurerm_subscription_policy_remediation" "va_auto_provisioning_remediation" {
  count                = var.autoprovision ? 1 : 0
  name                 = "${azurerm_subscription_policy_assignment.va_auto_provisioning[0].name}-remediation"
  subscription_id      = data.azurerm_subscription.current.id
  policy_assignment_id = azurerm_subscription_policy_assignment.va_auto_provisioning[0].id
  lifecycle {
    ignore_changes = [ 
      subscription_id
     ]
  }
}

/*
resource "azurerm_subscription_policy_assignment" "arc-containers-auto-provisioning" {
  name                 = "mdc-arc-kubernetes-autoprovisioning"
  display_name         = "Configure Azure Arc enabled Kubernetes clusters to install the Azure Policy extension"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0adc5395-9169-4b9b-8687-af838d69410a"
  subscription_id      = data.azurerm_subscription.current.id
  identity {
    type = "SystemAssigned"
  }
  location   = var.location
  parameters = jsonencode({ vaType = { value = "default" } })
  // TF is causing destroys where it shouldnt be (known after apply - could be a 1.6 bug)
  lifecycle {
    ignore_changes = [subscription_id]
  }
}

resource "azurerm_role_assignment" "arc-containers-auto-provisioning-identity-role" {
  depends_on           = [azurerm_subscription_policy_assignment.arc-containers-auto-provisioning]
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Virtual nmachin"
  principal_id         = azurerm_subscription_policy_assignment.arc-containers-auto-provisioning.identity[0].principal_id
  lifecycle {
    ignore_changes = [
      role_definition_id,
      scope
    ]
  }
}
*/

resource "azurerm_security_center_automation" "la-exports" {
  name                = "ExportToWorkspace"
  location            = var.location
  resource_group_name = var.resource_group_name

  action {
    type        = "loganalytics"
    resource_id = var.log_analytics_resource_id
  }

  source {
    event_source = "Alerts"
    rule_set {
      rule {
        property_path  = "Severity"
        operator       = "Equals"
        expected_value = "High"
        property_type  = "String"
      }
      rule {
        property_path  = "Severity"
        operator       = "Equals"
        expected_value = "Medium"
        property_type  = "String"
      }
    }
  }

  source {
    event_source = "SecureScores"
  }

  source {
    event_source = "SecureScoreControls"
  }

  scopes = [data.azurerm_subscription.current.id]
  lifecycle {
    ignore_changes = [tags]
  }
}

