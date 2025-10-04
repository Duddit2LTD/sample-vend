variable "BOOTSTRAP" {
  description = "Set this to true the platform is being bootstrapped, this will enable public access to the storage to facilitate the state being migrated."
  type = bool
  default = false
}

variable "BOOTSTRAPPED" {
  description = "Internal variable, set to indicate the platform was bootstrapped."
  type = number
  default = 2
}

variable "elz" {
  type = object(
    {
      bastion_security_groups = map(
        object(
          {
            bastion_group_id   = string
            bastion_group_name = string
      }))
      bastion_users_group_ids = map(string)
      bastion_users_group_names = map(string)
      monitor_contributor_security_groups = map(
        object(
          {
            monitor_contributor_group_id   = string
            monitor_contributor_group_name = string
      }))
      monitor_contributor_group_ids = map(string)
      monitor_contributor_group_names = map(string)      
      connectivity = map(object(
        {
          bastion_cidr                = string
          bastion_resource_group_id   = string
          bastion_resource_group_name = string
          bastion_vnet_id             = optional(string, null)
          bastion_vnet_name           = string
          default_root_table_id       = optional(string, null)
          hub_vnet_id                 = optional(string, null)
          region_cidr                 = string
          resource_group_name         = string
          subscription_id             = string
          vwan_hub_cidr               = optional(string, null)
          vwanhub_id                  = optional(string, null)
          vwanhub_name                = optional(string, null)
          hub_router_ip               = optional(string, null)
        }
      ))
      management = object(
        {
          automation = map(object(
            {
              account_name        = string
              resource_group_name = string
              resource_id         = string
              subscription_id     = string
          }))
          logging = map(object(
            {
              workspace_id        = string
              workspace_name      = string
              resource_group_name = string
              resource_id         = string
              subscription_id     = string
          }))
      })
      dns = object(
        {
          resource_group_name = string
          subscription_id     = string
          zones               = map(string)
      })
      ddos                         = string
      appowners_role_id            = string
      networkmanagement_role_id    = string
      securityops_role_id          = string
      subowners_role_id            = string
      devopsrole_role_id           = string
      private_dns_group_id         = string
      private_dns_group_name       = string
      identity_management_group    = string
      online_management_group      = string
      corp_management_group        = string
      sandbox_management_group     = string
      decomission_management_group = string
      identity = object(
        {
          adcs = map(list(string))
      })
      billing = object(
        {
          billing_account_name    = optional(string, null)
          billing_profile_name    = optional(string, null)
          invoice_section_name    = optional(string, null)
          enrollment_account_name = optional(string, null)
          customer_account_name   = optional(string, null)
      })
      securitycenter = object(
        {
          sccontact   = string
          scemail     = string
          sctelephone = string
      })
  })
  description = "The ELZ data package to utilise for configuration"
}
