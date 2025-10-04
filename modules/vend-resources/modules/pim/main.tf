// Get role from data resource if the role definition 
data "azurerm_role_definition" "role" {
  count = var.role_definition != "" ? 1 : 0
  name  = var.role_definition
}

resource "time_static" "requesttime" {
  triggers = {
    principalId      = var.principal_id
    roleDefinitionId = var.role_definition_id
    roleDefinition   = var.role_definition
    requestType      = var.request_type
    assignmentType   = var.assignment_type
  }
}

locals {
  roledef = can(regex("^/providers/Microsoft.Authorization/roleDefinitions/", var.role_definition_id)) ? var.role_definition_id : var.role_definition_id != "" ? "/providers/Microsoft.Authorization/roleDefinitions/${var.role_definition_id}" : data.azurerm_role_definition.role[0].id
}

// Generate a new guid for the eligible schedule request whever principalId, roleDefinitionId or requestType changes
resource "random_uuid" "eligible_schedule_request_id" {
  keepers = {
    principalId      = var.principal_id
    roleDefinitionId = var.role_definition_id
    roleDefinition   = var.role_definition
    requestType      = var.request_type
    assignmentType   = var.assignment_type
    requesttime      = timeadd(time_static.requesttime.rfc3339, "5m")
  }
}

locals {
  expiration = var.assignment_days == 0 ? {
    type = "NoExpiration"
    } : {
    duration = "P${var.assignment_days}D"
    type     = "AfterDuration"
  }
}

resource "azapi_resource_action" "tf_pim_assignment_eligable" {
  count       = var.assignment_type == "eligable" ? 1 : 0
  type        = "Microsoft.Authorization/roleEligibilityScheduleRequests@2022-04-01-preview"
  resource_id = "${var.scope_id}/providers/Microsoft.Authorization/roleEligibilityScheduleRequests/${random_uuid.eligible_schedule_request_id.result}"
  method      = "PUT"
  body = jsonencode({
    properties = {
      principalId      = var.principal_id
      requestType      = var.request_type
      roleDefinitionId = local.roledef
      scheduleInfo = {
        expiration    = local.expiration
        startDateTime = "${timeadd(time_static.requesttime.rfc3339, "5m")}"
      }
    }
  })
  lifecycle {
    replace_triggered_by = [
      random_uuid.eligible_schedule_request_id.id
    ]
  }
}

resource "azapi_resource_action" "tf_pim_assignment_permanent" {
  count       = var.assignment_type != "eligable" ? 1 : 0
  type        = "Microsoft.Authorization/roleAssignmentScheduleRequests@2022-04-01-preview"
  resource_id = "${var.scope_id}/providers/Microsoft.Authorization/roleAssignmentScheduleRequests/${random_uuid.eligible_schedule_request_id.result}"
  method      = "PUT"
  body = jsonencode({
    properties = {
      principalId      = var.principal_id
      requestType      = var.request_type
      justification    = "justification"
      roleDefinitionId = local.roledef
      scheduleInfo = {
        expiration    = local.expiration
        startDateTime = "${timeadd(time_static.requesttime.rfc3339, "5m")}"

      }
    }
  })
  lifecycle {
    replace_triggered_by = [
      random_uuid.eligible_schedule_request_id.id
    ]
  }
}

data "azapi_resource" "role_id_policy" {
  depends_on             = [azapi_resource_action.tf_pim_assignment_eligable, azapi_resource_action.tf_pim_assignment_permanent]
  type                   = "Microsoft.Authorization/roleManagementPolicyAssignments@2020-10-01"
  parent_id              = var.scope_id
  name                   = "?$filter=roleDefinitionId%20eq%20%27/${local.roledef}%27"
  response_export_values = ["*"]
}

resource "azapi_resource_action" "roleManagementPolicy" {
  type        = "Microsoft.Authorization/roleManagementPolicies@2020-10-01"
  resource_id = jsondecode(data.azapi_resource.role_id_policy.output).value.0.properties.policyId
  method      = "PATCH"
  body = jsonencode({
    properties = {
      rules = concat(
        length(var.approvers) > 0 ? [
          {
            ruleType = "RoleManagementPolicyApprovalRule"
            id       = "Approval_EndUser_Assignment"
            target = {
              caller              = "EndUser"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
            setting = {
              isApprovalRequired               = true
              isApprovalRequiredForExtension   = false
              isRequestorJustificationRequired = true
              approvalMode                     = "SingleStage"
              approvalStages = [
                {
                  approvalStageTimeOutInDays      = 1
                  isApproverJustificationRequired = true
                  escalationTimeInMinutes         = 0
                  primaryApprovers                = var.approvers
                  isEscalationEnabled             = false
                }
              ]
            }
          }
        ] : [],
        [
          {
            ruleType             = "RoleManagementPolicyExpirationRule"
            id                   = "Expiration_Admin_Eligibility"
            isExpirationRequired = var.assignment_expires
            maximumDuration      = "P${var.assignment_days}D"
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Eligibility"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType             = "RoleManagementPolicyExpirationRule"
            id                   = "Expiration_Admin_Assignment"
            isExpirationRequired = var.assignment_expires
            maximumDuration      = "P${var.assignment_days}D"
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Eligibility"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType             = "RoleManagementPolicyExpirationRule"
            id                   = "Expiration_EndUser_Assignment"
            isExpirationRequired = true
            maximumDuration      = "PT${var.max_duration}H"
            target = {
              caller              = "EndUser"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType     = "RoleManagementPolicyEnablementRule"
            id           = "Enablement_EndUser_Assignment"
            enabledRules = concat(var.mfa_required ? ["MultiFactorAuthentication"] : [], var.justification_required ? ["Justification"] : [], var.ticket_required ? ["Ticketing"] : [])
            target = {
              caller              = "EndUser"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = []
              inheritableSettings = []
              enforcedSettings    = []
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Requestor_Admin_Eligibility"
            notificationType           = "Email"
            recipientType              = "Requestor"
            isDefaultRecipientsEnabled = var.notify_assign_eligable_user
            notificationLevel          = "All"
            notificationRecipients     = var.notify_assign_eligable_user_emails
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Eligibility"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Approver_Admin_Eligibility"
            notificationType           = "Email"
            recipientType              = "Approver"
            isDefaultRecipientsEnabled = var.notify_assign_eligable_approver
            notificationLevel          = "All"
            notificationRecipients     = var.notify_assign_eligable_approver_emails
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Eligibility"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Admin_Admin_Eligibility"
            notificationType           = "Email"
            recipientType              = "Admin"
            isDefaultRecipientsEnabled = var.notify_assign_eligable_admin
            notificationLevel          = "All"
            notificationRecipients     = var.notify_assign_eligable_admin_emails
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Eligibility"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Admin_Admin_Assignment"
            notificationType           = "Email"
            recipientType              = "Admin"
            isDefaultRecipientsEnabled = var.notify_assign_active_admin
            notificationLevel          = "All"
            notificationRecipients     = var.notify_assign_active_admin_emails
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Requestor_Admin_Assignment"
            notificationType           = "Email"
            recipientType              = "Requestor"
            isDefaultRecipientsEnabled = var.notify_assign_active_user
            notificationLevel          = "All"
            notificationRecipients     = var.notify_assign_active_user_emails
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Approver_Admin_Assignment"
            notificationType           = "Email"
            recipientType              = "Approver"
            isDefaultRecipientsEnabled = var.notify_assign_active_approver
            notificationLevel          = "All"
            notificationRecipients     = var.notify_assign_active_approver_emails
            target = {
              caller              = "Admin"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Admin_EndUser_Assignment"
            notificationType           = "Email"
            recipientType              = "Admin"
            isDefaultRecipientsEnabled = var.notify_activate_admin
            notificationLevel          = "All"
            notificationRecipients     = var.notify_activate_admin_emails
            target = {
              caller              = "EndUser"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Requestor_EndUser_Assignment"
            notificationType           = "Email"
            recipientType              = "Requestor"
            isDefaultRecipientsEnabled = var.notify_activate_admin
            notificationLevel          = "All"
            notificationRecipients     = var.notify_activate_admin_emails
            target = {
              caller              = "EndUser"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          },
          {
            ruleType                   = "RoleManagementPolicyNotificationRule"
            id                         = "Notification_Approver_EndUser_Assignment"
            notificationType           = "Email"
            recipientType              = "Approver"
            isDefaultRecipientsEnabled = var.notify_activate_approver
            notificationLevel          = "All"
            target = {
              caller              = "EndUser"
              operations          = ["All"]
              level               = "Assignment"
              targetObjects       = null
              inheritableSettings = null
              enforcedSettings    = null
            }
          }
        ]
      )
    }
  })
}
