variable "subscription_id" {
  type        = string
  default     = ""
  nullable    = false
  description = <<DESCRIPTION
The id of a pre existing subscription to be used instead of creating a new one.

The string must be comprised of a-z, A-Z, 0-9, - and _.
The maximum length is 63 characters.

DESCRIPTION
  validation {
    condition     = can(regex("^$|^[a-f\\d]{4}(?:[a-f\\d]{4}-){4}[a-f\\d]{12}$", var.subscription_id))
    error_message = "Must be empty, or a GUID in the format xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx. All letters must be lowercase."
  }
}

variable "subscription_alias_name" {
  type        = string
  default     = ""
  nullable    = false
  description = <<DESCRIPTION
The name of the subscription alias.

The string must be comprised of a-z, A-Z, 0-9, - and _.
The maximum length is 63 characters.

You may also supply an empty string if you do not want to create a new subscription alias.
In this scenario a `subscription_id` must be supplied.
DESCRIPTION
  validation {
    condition     = can(regex("^$|^[a-zA-Z0-9-_]{1,63}$", var.subscription_alias_name))
    error_message = "Valid characters are a-z, A-Z, 0-9, -, _."
  }
}

variable "subscription_display_name" {
  type        = string
  default     = ""
  nullable    = false
  description = <<DESCRIPTION
The display name of the subscription alias.

The string must be comprised of a-z, A-Z, 0-9, -, _ and space.
The maximum length is 63 characters.

You may also supply an empty string if you do not want to create a new subscription alias.
In this scenario, a `subscription_id` must be supplied.
DESCRIPTION
  validation {
    condition     = can(regex("^$|^[a-zA-Z0-9-_ ]{1,63}$", var.subscription_display_name))
    error_message = "Valid characters are a-z, A-Z, 0-9, -, _, and space."
  }
}

variable "subscription_workload" {
  type        = string
  default     = "Production"
  nullable    = false
  description = <<DESCRIPTION
The billing scope for the new subscription alias.

The workload type can be either `Production` or `DevTest` and is case sensitive.

You may also supply an empty string if you do not want to create a new subscription alias.
In this scenario, a `subscription_id` must be supplied.
DESCRIPTION
  validation {
    condition     = can(regex("^$|^(Production|DevTest)$", var.subscription_workload))
    error_message = "The workload type can be either Production or DevTest and is case sensitive."
  }
}

variable "subscription_management_group_id" {
  type        = string
  default     = ""
  nullable    = false
  description = <<DESCRIPTION
The destination management group ID for the new subscription.

**Note:** Do not supply the display name.
The management group ID forms part of the Azure resource ID. E.g.,
`/providers/Microsoft.Management/managementGroups/{managementGroupId}`.
DESCRIPTION
  validation {
    condition     = can(regex("^$|^[().a-zA-Z0-9_-]{1,90}$", var.subscription_management_group_id))
    error_message = "The management group ID must be between 1 and 90 characters in length and formed of the following characters: a-z, A-Z, 0-9, -, _, (, ), and a period (.)."
  }
}

variable "subscription_tags" {
  type        = map(string)
  default     = {}
  nullable    = false
  description = <<DESCRIPTION
A map of tags to assign to the newly created subscription.
Only valid when `subsciption_alias_enabled` is set to `true`.

Example value:

```terraform
subscription_tags = {
  mytag  = "myvalue"
  mytag2 = "myvalue2"
}
```
DESCRIPTION
}

variable "decomission_management_group_id" {
  type        = string
  default     = ""
  nullable    = false
  description = <<DESCRIPTION
The destination management group ID when the subscription is decomissioned.

**Note:** Do not supply the display name.
The management group ID forms part of the Azure resource ID. E.g.,
`/providers/Microsoft.Management/managementGroups/{managementGroupId}`.
DESCRIPTION
  validation {
    condition     = can(regex("^$|^[().a-zA-Z0-9_-]{1,90}$", var.decomission_management_group_id))
    error_message = "The management group ID must be between 1 and 90 characters in length and formed of the following characters: a-z, A-Z, 0-9, -, _, (, ), and a period (.)."
  }
}

# Billing account name, mandatory

variable "billing_account_name" {
  type        = string
  default     = ""
  nullable    = false
  description = "Provide your billing account name, this can be retrieved from accounts and billing"
}

# MCA Account data
variable "billing_profile_name" {
  type        = string
  default     = ""
  nullable    = false
  description = "Provide your billing profile name, this can be retrieved from accounts and billing"
}

variable "invoice_section_name" {
  type        = string
  default     = ""
  nullable    = false
  description = "Provide your invoice section name, this can be retrieved from accounts and billing"
}

# EA Enrollment data
variable "enrollment_account_name" {
  type        = string
  default     = ""
  nullable    = false
  description = "Provide your enrollment account name, this can be retrieved from accounts and billing"
}

# Partner Account data
variable "customer_name" {
  type        = string
  default     = ""
  nullable    = false
  description = "Provide your enrollment account name, this can be retrieved from accounts and billing"
}

# Validation

check "enrollmentdata" {
  assert {
    condition = var.subscription_id != "" || (var.subscription_id == "" && var.billing_account_name != "" && (
      (var.billing_profile_name != "" && var.invoice_section_name != "" && var.enrollment_account_name == "" && var.customer_name == "") ||
      (var.billing_profile_name == "" && var.invoice_section_name == "" && var.enrollment_account_name != "" && var.customer_name == "") ||
      (var.billing_profile_name == "" && var.invoice_section_name == "" && var.enrollment_account_name == "" && var.customer_name != "")
    ))
    error_message = "If creating a subscription you must supply billing_account_name and either billing_profile_name and invoice_section_name (MCA), enrollment_account_name (EA) or customer_name (Partner) variables"
  }
}

check "subscriptiondata" {
  assert {
    condition     = var.subscription_id != "" || (var.subscription_id == "" && var.subscription_alias_name != "" && var.subscription_display_name != "" && var.subscription_workload != "")
    error_message = "If creating a subscription you must supply subscription_alias_name, subscription_display_name and subscription_workload variables"
  }
}
