variable "location" {
  type        = string
  description = "The primary location of resources deployed by this module."
}

variable "create_paired" {
  type = bool
  default = false
  description = "Should this environment be created as a region paired configuration"
}

variable "global_setup" {
  type = bool
  default = false
  description = "Determines if this iteration is the global setup, which houses all global components"
}

variable "no_resources" {
  type = bool
  default = false
  description = "Determines if this iteration should ignore resource deployment"
}

# Definition of the workload (or group of workloads)
variable "workload_name" {
  type        = string
  description = "Workload(s) name, used to create the subscription name and set naming conventions for the vended components, if not supplied the name will align to the devops repository name"
  default = null
}

variable "workload_environment" {
  type        = string
  description = "Workload environment name used within naming of resources if required"
  default = ""
}

variable "workload_environments" {
  type = string
  description = "Workload environments in a CSV list"
}

variable "workload_subtypes" {
  type = string
  description = "Workload subtypes in a CSV list"
}

variable "workload_regions" {
  type = string
  description = "Workload regions in a CSV list"
}

variable "workload_pairs" {
  type = string
  description = "Workload pairs in a CSV list"
}

# Subscription and Management Group Settings

variable "subscription_id" {
  description = "Supply the subscription id of a pre-existing subscription, which will be leveraged rather than creating a new one"
  type = string
  default = "" 
}

variable "paired_subscription_id" {
  description = "Supply the subscription id of a pre-existing subscription, which will be leveraged rather than creating a new one for the paired region if deploying as a pair"
  type = string
  default = "" 
}

variable "subscription_archetype" {
  description = "Supply the archetype to place the subscription into, either Corp, Online, Sandbox, or provide a custom management group id"
  type    = string
  default = "Sandbox"
}

variable "subscription_type" {
  type        = string
  description = "Subscription type e.g. Production, Testing, Development or Sandbox (only Production will create a production subscription type), this is used to derive naming conventions and determine the subscription offer"
  validation {
    condition = var.subscription_type == "Production" || var.subscription_type == "Staging" || var.subscription_type == "Testing" || var.subscription_type == "Development" || var.subscription_type == "Sandbox"
    error_message = "Subscription type must be either Production, Testing, Development or Sandbox"
  }
  default = "Production"
}

variable "subscription_workload" {
  type = string
  description = "Defaults to app landing zones, however can be overrided including to null to remove slug moniker for infrastructure components"
  default = "app"
}

variable "subscription_budget" {
  type = number
  description = "The budget to assign the subscription on a per monthly basis"
  default = 100
  validation {
    condition = var.subscription_budget > 20
    error_message = "The minimum monthly expenditure per subscription is 20 currency units"
  }
}

variable "company_prefix" {
  type        = string
  description = "Three letter company prefix to utilise when naming subscriptions"
}

// Tagging
variable "tags" {
  type = map(string)
  description = "Provide your standard tagging, or custom tagging for this workload"
}

# Support Resources
variable "keyvault_enabled" {
  type = bool 
  description = "Should the subscription be given a default keyvault for CMK and other secrets"
  default = true
}
variable "keyvault_sku" {
  type = string
  description = "The sku to use when building keyvaults"
  default = "standard"
}
variable "des_enabled" {
  type = bool 
  description = "Should a disk encryption set be deployed within the subscription for IaaS CMK"
  default = true
}

# Alerting
variable "alert_webhooks" {
  description = "Provide a list of webhook alert destinations, and associated URLS"
  type = list(object(
    {
      name  = string
      webhook = string
      use_common_schema = optional(bool,true)
    }))
  default = []
}

variable "alert_emails" {
  description = "Provide a list of email alert destinations, and associated email addresses"
  type = list(object(
    {
      name  = string
      email = string
      use_common_schema = optional(bool,true)
    }))
  default = []
}

# Network Variables 

variable "virtual_network_enabled" {
  type        = bool
  description = "Determines if the LZ has a virtual network deployed"
  default     = true
}
variable "hub_peering_enabled" {
  type        = bool
  description = "Determines if the LZ virtual network is peered with the respective regional hub"
  default     = true
}
variable "network_watcher_enabled" {
  type        = bool
  description = "Determines if network watcher should be deployed within the subscription"
  default     = true
}
variable "virtual_network_address_space" {
  type        = string
  description = "Provide the address space for the primary virtual network (overriding integrated IPAM)"
}
variable "paired_virtual_network_address_space" {
  type        = string
  description = "Provide the address space for the secondary virtual network in the paired region (overriding integrated IPAM)"
  default = null
}
variable "private_link_subnet_size" {
  type = number
  description = "Provide the subnet size (CIDR format) for the private link subnet, or 0 to disable"
  default = 28
}
variable "private_link_subnet_override" {
  type = string
  description = "Override the private link subnet with a specific full cidr network range"
  default = null
}
variable "link_pdns" {
  type = bool
  default = false
  description = "Should this subnet link private dns zones, if not any components will need external dns resolution to be functional"
}
variable "dnsservers" {
  type = list(string)
  default = null
}
variable "deploy_nsg_baseline" {
  type = bool
  description = "Deploy the NSG baseline configuration for the virtual network"
  default = true
}
variable "nsg_baseline_start_ordinal" {
  type = number
  description = "Starting ordinal for nsg baseline"
  default = 100
}
variable "custom_nsg_rules" {
  description = "Custom NSG Rules, and any asgs with priorities from nsg_baseline_start_ordinal+100 through to 4000"
  type = list(object(
    {
      name                                = string
      priority                            = number
      access                              = string
      direction                           = string
      destinationAddressPrefix            = optional(string,null)
      destinationAddressPrefixes          = optional(list(string),[])
      destinationApplicationSecurityGroup = optional(string,"")
      destinationPortRange                = string
      protocol                            = string
      sourceAddressPrefix                 = optional(string,null)
      sourceAddressPrefixes               = optional(list(string),[])
      sourceApplicationSecurityGroup      = optional(string,"")
      sourcePortRange                     = string
    }
  ))
  default = []
}
variable "use_1918_routes" {
  description = "Use RFC1918 routes to improve CICD communication capabilities"
  type = bool
  default = false
}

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

# CICD Agent Variables

variable "cicd_agent_enabled" {
  description = "Should Azure Devops cicd agent and storage area be vended / amended."
  type = bool 
  default = true
}
variable "cicd_agent_adminuser" {
  description = "Administrative username for cicd agent"
  type = string
}
variable "cicd_agent_sku" {
  description = "The virtual machine sku to utilise for the cicd agent"
  type        = string
  default     = "Standard_B2ms"
}
variable "cicd_agent_os" {
  description = "OS for CICD agent, Linux or Windows"
  type = string
  default = "Linux"
  validation {
    condition = var.cicd_agent_os == "Linux" || var.cicd_agent_os == "Windows"
    error_message = "The cicd_agent_os must be either Linux or Windows"
  }      
}
variable "cicd_agent_asgs" {
  description = "List of asgs to be assigned to the cicd agent if required"
  type = list(string)
  default = []
}
variable "cicd_agent_image_id" {
  description = "Image id to be utilised for CICD agent, can leverage pre-existing images from gallery locations"
  type = string
  default = null
}
variable "cicd_agent_image_reference" {
  description ="Specify the image reference to use for the CICD agent, should be null if supplying an image id"
  type = object(
    {
      publisher = string
      offer     = string
      sku       = string
      version   = string
    }
  )
  default = {
    publisher = "canonical"
    offer = "0001-com-ubuntu-server-jammy"
    sku = "22_04-lts-gen2"
    version = "latest"
  }  
}
variable "cicd_agent_min_agents" {
  description = "Specify the minimum number of agents to hold on standby for this pipeline"
  type = number
  default = 0
}
variable "cicd_agent_max_agents" {
  description = "Specify the maximum number of agents available for this pipeline"
  type = number
  default = 2
}
variable "cicd_agent_timeout" {
  description = "Specify the idle time of agents for this pipeline"
  type = number
  default = 5
}
variable "cicd_agent_refresh_agents" {
  description = "Refresh all agents after each pipeline run"
  type = bool
  default = false
}
variable "cicd_enable_appdev" {
  type = bool
  description = "Allow application developer role for CICD agent to facilitate app registration creation and management.  High security environments will default to off and central control of application registrations."
  default = true
}
variable "cicd_enable_appdev_reader" {
  type = bool
  description = "Allow application reader role for CICD agent to facilitate access to read other application configurations.  High security environments will default to off and central control of application registrations."
  default = false
}
variable "cicd_setup_identity" {
  type = bool
  description = "Setup the ADO service connection and identity within the specified project"
  default = false
}

# Backup and Recovery items 
variable "recovery_create_rsv_backup" {
  type = bool
  description = "Create a recovery services vault for backup purposes"
  default = false
}
variable "recovery_create_rsv_asr" {
  type = bool
  description = "Create a recovery services vault forazure site recovery purposes"
  default = false
}
variable "rsv_use_private_endpoint" {
  type = bool
  description = "Create private endpoints for the recovery services vault services"
  default = true
}
variable "rsv_backup_policies_vm" {
  description = "A list of map of backup policy objects where the key is the name of the policy. Review Azure documentation for comprehensive information."
  type = map(object({
    timezone                       = optional(string, "UTC") # [Allowed values](https://jackstromberg.com/2017/01/list-of-time-zones-consumed-by-azure/)
    backup_time                    = string                  # Time of day to perform backup in 24h format, e.g. 23:00
    backup_frequency               = string                  # Frequency of backup, supported values 'Hourly', 'Daily', 'Weekly'
    policy_type                    = optional(string, "V2")  # set to V1 or V2, see [here](https://learn.microsoft.com/en-us/azure/backup/backup-azure-vms-enhanced-policy?tabs=azure-portal)
    instant_restore_retention_days = optional(number)        # Between 1-5 for var.policy_type V1, 1-30 for V2
    backup_hour_interval           = optional(number)        # Interval of which backup is triggered. Allowed values are: 4, 6, 8 or 12. Used if backup_frequency is set to Hourly.
    backup_hour_duration           = optional(number)        # Duration of the backup window in hours. Value between 4 and 24. Used if backup_frequency is Hourly. Must be a multiplier of backup_hour_interval
    retention = optional(object({
      daily_backups_retention   = optional(number)           # Number of daily backups to retain, must be between 7-9999. Required if backup_frequency is Daily
      weekly_backups_retention  = optional(number)           # Number of weekly backups to retain, must be between 1-9999. 
      weekdays                  = optional(list(string))     # The day in the week of backups to retain. Used for weekly retention.
      monthly_backups_retention = optional(number)           # Number of monthly backups to retain, must be between 1-9999. 
      months_weekdays           = optional(list(string))     # The day in the week of backups to retain. Used for monthly retention configuration
      months_weeks              = optional(list(string))     # Weeks of the month to retain backup of. Must be First, Second, Third or Last. Used for monthly retention configuration
      months_days               = optional(list(number))     # The days in the month to retain backups of. Must be between 1-31. Used for monthly retenion configuration
      months_include_last_days  = optional(bool, false)      # Whether to include last day of month, used if either months_weekdays, months_weeks or months_days is set. 
      yearly_backups_retention  = optional(number)           # Number of yearly backups to retain, must be between 1-9999. 
      yearly_months             = optional(list(string))     # The months of the year to retain backups of. Values most be names of the month with capital case. Used for yearly retention configuration
      yearly_weekdays           = optional(list(string))     # The day in the week of backups to retain. Used for yearly retention configuration
      yearly_weeks              = optional(list(string))     # Weeks of the month to retain backup of. Must be First, Second, Third or Last. Used for yearly retention configuration
      yearly_days               = optional(list(number))     # The days in the month to retain backups of. Must be between 1-31. Used for monthly retention configuration
      yearly_include_last_days  = optional(bool, false)      # Whether to include last day of month, used if either months_weekdays, months_weeks or months_days is set. 

    }))
  }))
  default = {}
}
variable "recovery_point_retention_in_minutes" {
  type = number
  default = 24 * 60
  description = "Recovery point retention in minutes for the azure site recovery policy (default 24 hours)"
}
variable "application_consistent_snapshot_frequency_in_minutes" {
  type = number
  default = 4 * 60
  description = "Frequency of application snapshots in minutes (default 4 hours)"
}