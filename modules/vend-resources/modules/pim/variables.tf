variable "scope_id" {
    type = string
    description = "Enter the scope of the assigment, in resource id fashion"
}
variable "principal_id" {
    type = string
    description = "Enter the principal id to provide the pim assignment/entitlement to"
}
variable "role_definition" {
    type = string
    description = "Enter the role definition name to utilise for the PIM assignment/entitlement"
    default = ""
}
variable "role_definition_id" {
    type = string
    description = "Enter the role definition id to utilise for the PIM assignment/entitlement"
    default = ""
}
variable "request_type" {
    type = string
    default = "AdminAssign"
    description = "Enter the type of request typically its AdminAssign given the code is automating it"
}
variable "assignment_days" {
    type = number
    default = 365
    description = "Enter the number of days for the assignment / eligability to last, this can be a year or in the case of assigned a maximum of 6 months"
}
variable "assignment_expires" {
    type = bool
    default = true
    description = "Determine if the assignment expires, set to false for no expiration"  
}
variable "assignment_type" {
    type = string 
    default = "eligable"
    description = "The type of assignment, eligable or permanent"
    validation {
     condition = var.assignment_type == "eligable" || var.assignment_type == "permanent"
     error_message = "Assignment type must be either eligable or permanent"
    }
}

// Activation settings
variable "max_duration" {
  type = number
  default = 8
  description = "Specify the maximum duration of this pim eligability when utilised in hours."
}
variable "mfa_required" {
  type = bool
  default = true
  description = "Specify if MFA is required to activate this pim eligability"
}
variable "justification_required" { 
  type = bool
  default = true
  description = "Specify if justification is required during activation of this pim eligability"
}
variable "ticket_required" { 
  type = bool
  default = true
  description = "Specify if a ticket number is required during activation of this pim eligability"
}
variable "approvers" {
  type = list(object(
    {
        id = string
        description = string
        userType = string
    }
  ))
  default = []
  description = "Specify a list of approvers, groups, users if required"
}


// Notification Settings

variable "notify_assign_eligable_user" {
  type = bool
  default = true
  description = "Notification to the assigned user (assignee)"
}
variable "notify_assign_eligable_user_emails" {
  type = list(string)
  default = []
  description = "Additional emails for user notification on assignment"
}
variable "notify_assign_eligable_approver" {
  type = bool
  default = true
  description = "Requests to approve a role assignment renewal/extension"
}
variable "notify_assign_eligable_approver_emails" {
  type = list(string)
  default = []
  description = "Additional emails for approver notification on renewal/extension"
}
variable "notify_assign_eligable_admin" {
  type = bool
  default = true
  description = "Role assignment alerts for eligable roles"
}
variable "notify_assign_eligable_admin_emails" {
  type = list(string)
  default = []
  description = "Additional emails for admin notification on assignment"
}


variable "notify_assign_active_user" {
  type = bool
  default = true
  description = "Notification to the assigned user (assignee)"
}
variable "notify_assign_active_user_emails" {
  type = list(string)
  default = []
  description = "Additional emails for user notification on assignment"
}
variable "notify_assign_active_approver" {
  type = bool
  default = true
  description = "Requests to approve a role assignment renewal/extension"
}
variable "notify_assign_active_approver_emails" {
  type = list(string)
  default = []
  description = "Additional emails for user approvals on assignment"
}
variable "notify_assign_active_admin" {
  type = bool
  default = true
  description = "Role assignment alerts for active roles"
}
variable "notify_assign_active_admin_emails" {
  type = list(string)
  default = []
  description = "Additional emails for role assignment"
}


variable "notify_activate_user" {
  type = bool
  default = true
  description = "Notification to the assigned user (assignee) on activation"
}
variable "notify_activate_user_emails" {
  type = list(string)
  default = []
  description = "Additional emails for role activation"
}
variable "notify_activate_approver" {
  type = bool
  default = true
  description = "Notify admin on activation"
}
variable "notify_activate_admin" {
  type = bool
  default = true
  description = "Role activate alerts to admin users"
}
variable "notify_activate_admin_emails" {
  type = list(string)
  default = []
  description = "Role activate admin additional emails"
}

check "role_definition" {
  assert {
    condition     = var.role_definition !="" || var.role_definition_id !=""
    error_message = "You must supply either a named role definition, or a role definition id."
  }
}

