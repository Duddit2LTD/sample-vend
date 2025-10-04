variable "location" {
  description = "Default Location"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group to locate export settings"
  type        = string
}

variable "sccontact" {
  description = "Security Center Contact Name"
  type        = string
}

variable "scemail" {
  description = "Security Center Contact Email"
  type        = string
}

variable "sctelephone" {
  description = "Security Center Contact Telephone"
  type        = string
}

variable "enableappsecurity" {
  description = "Enable App Security (MCAS)"
  type        = bool
  default     = true
}

variable "enabledefenderatp" {
  description = "Enable Defender ATP (WDATP)"
  type        = bool
  default     = true
}

variable "enablesentinel" {
  description = "Enable Sentinel"
  type        = bool
  default     = true
}

variable "autoprovision" {
  description = "Enable Defender Autoprovision"
  type        = bool
  default     = true
}

variable "log_analytics_resource_id" {
  description = "Log Analytics Resource Id"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace Id"
  type        = string
}

variable "log_analytics_workspace_region" {
  description = "Log Analytics region"
  type        = string
}

variable "arm_plan" {
  description = "Defender ARM Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    Subplan     = "PerSubscription"
  }
}

variable "cloudposture_plan" {
  description = "Defender CSPM Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    Extensions = [
      {
        name      = "SensitiveDataDiscovery"
        isEnabled = "True"
      },
      {
        name      = "ContainerRegistriesVulnerabilityAssessments"
        isEnabled = "True"
      },
      {
        name      = "AgentlessDiscoveryForKubernetes"
        isEnabled = "True"
      },
      {
        name                          = "AgentlessVmScanning"
        isEnabled                     = "True"
        additionalExtensionProperties = "{\"ExclusionTags\":\"[{\\\"key\\\":\\\"noscan\\\",\\\"value\\\":\\\"true\\\"}]\"}"
      }
    ]
  }
}

variable "virtualmachine_plan" {
  description = "Virtual Machine Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    Subplan     = "P2"
    Extensions = [
      {
        name      = "MdeDesignatedSubscription"
        isEnabled = "True"
      },
      {
        name                          = "AgentlessVmScanning"
        isEnabled                     = "True"
        additionalExtensionProperties = "{\"ExclusionTags\":\"[{\\\"key\\\":\\\"noscan\\\",\\\"value\\\":\\\"true\\\"}]\"}"
      }
    ]
  }
}

variable "storage_plan" {
  description = "Storage Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    Subplan     = "DefenderForStorageV2"
    Extensions = [
      {
        name                          = "OnUploadMalwareScanning"
        isEnabled                     = "True"
        additionalExtensionProperties = "{\"CapGBPerMonthPerStorageAccount\":\"5000\",\"ExclusionTags\":\"[{\\\"key\\\":\\\"noscan\\\",\\\"value\\\":\\\"true\\\"}]\"}"
      },
      {
        name                          = "SensitiveDataDiscovery"
        isEnabled                     = "True"
        additionalExtensionProperties = "{\"ExclusionTags\":\"[{\\\"key\\\":\\\"noscan\\\",\\\"value\\\":\\\"true\\\"}]\"}"
      }
    ]
  }
}

variable "api_plan" {
  description = "API Plan Settings"
  type = object({
    pricingTier = string
    SubPlan     = string
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    SubPlan     = "P1"
  }
}

variable "appservices_plan" {
  description = "App Services Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
  }
}

variable "keyvault_plan" {
  description = "KeyVault Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    Subplan     = "PerKeyVault"
  }
}

variable "sqlserver_plan" {
  description = "SQLServer Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
  }
}

variable "sqlservervm_plan" {
  description = "SQLServer Virtual Machine Plan Settings"
  type = object({
    Tier    = string
    Subplan = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    Tier = "Standard"
  }
}

variable "dns_plan" {
  description = "SQLServer Virtual Machine Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
  }
}

variable "opensourcedb_plan" {
  description = "Open Source Relational Databases Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
  }
}

variable "cosmosdb_plan" {
  description = "CosmosDB Database Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
  }
}

variable "containers_plan" {
  description = "Containers Plan Settings"
  type = object({
    pricingTier = string
    Subplan     = optional(string, null)
    Extensions = optional(list(object(
      {
        name                          = string
        isEnabled                     = string
        additionalExtensionProperties = optional(string)
    })), null)
  })
  default = {
    pricingTier = "Standard"
    Extensions = [
      {
        name      = "ContainerRegistriesVulnerabilityAssessments"
        isEnabled = "True"
      },
      {
        name      = "AgentlessDiscoveryForKubernetes"
        isEnabled = "True"
      }
    ]
  }
}
