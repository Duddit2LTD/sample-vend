variable "location" {
  type        = string
  description = "The primary location of resources deployed by this module."
}

# Definition of the workload (or group of workloads)
variable "workload_name" {
  type        = string
  description = "Workload(s) name, used to create the naming conventions for the vended components."
  validation {
    condition = var.workload_name != null && var.workload_name !=""
    error_message = "You must specify a workload name."
  }
}

variable "workload_environment" {
  type        = string
  description = "Workload environment name used within naming of resources if required"
  default = null
}

# Subscription and Management Group Settings

variable "subscription_id" {
  description = "Supply the subscription id of a pre-existing subscription, which will be leveraged rather than creating a new one"
  type = string
  default = "" 
}

variable "paired_is_same_id" {
  description = "Internal variable used to create region paired subscriptions."
  type = bool
  default = false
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
  description = "Provide your baseline tags to be used on resources within this vend operation"
}

# Support Resources
variable "keyvault_enabled" {
  type = bool 
  description = "Should the subscription be given a default keyvault for CMK and other secrets"
  default = true
}
variable "keyvault_sku" {
  type = string
  description = "The SKU of the keyvault to be deployed"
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

variable "deps" {
  description = "Internal variable used to influence graph build during terraform activities, add in dependant items from other resources to influence the graph"
  type = list(string)
  default = []
}