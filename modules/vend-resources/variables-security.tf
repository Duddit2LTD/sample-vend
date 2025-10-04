# Security Settings
variable "role_assignment_enabled" {
  type        = bool
  description = <<DESCRIPTION
Whether to create role assignments.
If enabled, supply the list of role assignments in `var.role_assignments`.
DESCRIPTION
  default     = true
}

# List of managed identities to be provided for the spoke
variable "managed_identities" {
  type = list(string)
  description = <<DESCRIPTION
List of user assigned managed identities to be created in the subscription.
This facilitates scoped permissions where you do not wish to pass wider RBAC to devops teams.
DESCRIPTION
  default = []
}

# Role assignments for security application
variable "role_assignments" {
  type = list(object({
    principal_id   = string,
    definition     = string,
    relative_scope = string,
  }))
  description = <<DESCRIPTION
Supply a list of objects containing the details of the role assignments to create.

Object fields:

- `principal_id`: The directory/object id of the principal to assign the role to, or using autoresolve, use: serviceprinciple for the created service principle(s), or the name of a requested managed identity
- `definition`: The role definition to assign. Either use the name or the role definition resource id.
- `relative_scope`: Scope relative to the created subscription. Leave blank for subscription scope, or select external scope for more powerful rbac

E.g.

```terraform
role_assignments = [
  # Example using role definition name:
  {
    principal_id   = "00000000-0000-0000-0000-000000000000",
    definition     = "Contributor",
    relative_scope = "",
  },
  # Example using role definition id and RG scope:
  {
    principal_id   = "11111111-1111-1111-1111-111111111111",
    definition     = "/providers/Microsoft.Management/managementGroups/mymg/providers/Microsoft.Authorization/roleDefinitions/aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa",
    relative_scope = "/resourceGroups/MyRg",
  }
]
```
DESCRIPTION
  default     = []
}

# Service Principle
variable "create_sp" {
  description = "Should a service principal be created for this subscription to support CICD activities, normally a CICD agent can leverage system assigned managed identity to limit blast radius."
  type = bool
  default = false
}

# Override role id's if needed or more granular custom roles are used.

variable "role_appowner_id" {
  type    = string
  description = "Provide a specific app owners roleid if overriding defaults"
  default = null
}
variable "role_netops_id" {
  type    = string
  description = "Provide a specific network operators roleid if overriding defaults"
  default = null
}
variable "role_secops_id" {
  type    = string
  description = "Provide a specific security operators roleid if overriding defaults"
  default = null
}
variable "role_subowners_id" {
  type    = string
  description = "Provide a specific subscription owners roleid if overriding defaults"
  default = null
}

variable "subscription_owners" {
  type = list(string)
  description = "List of subscription owners (objectid) relative to this workload, responsible for budget oversight and general ownership of the workload."
  default = []
}

variable "admin_owners" {
  type = list(string)
  description = "List of administrative owners (objectid) relative to this workload, who are given ownership of any components that require oversight."
  default = []
}
