variable "BOOTSTRAP" {
  description = "Internal variable, set to true the platform is being bootstrapped, this will enable public access to the storage to facilitate the state being migrated."
  type = bool
  default = false
}

variable "BOOTSTRAPPED" {
  description = "Internal variable, set during bootstrap to indicate what bootstrap level the platform is at."
  type = number
  default = null
}

variable "primary_connectivity_subscription_id" {
  type        = string
  description = "The connectivity subscription that contains the global DNS zones"
  default     = "8c87f60e-0584-44fe-83b6-21e74f64b5ad"
}

variable "private_dns_zone_resource_group" {
  type        = string
  description = "The private DNS zone resource group name which contains the global DNS zones"
  default     = "fbd-p-gbl-elz-conn-dns-rg"
}

variable "company_name" {
  type        = string
  description = "The name of the company"
  default     = "fbd"
}

variable "root_mg_id" {
  type        = string
  description = "The root management group id"
  default     = "4aac6235-0750-42c9-8628-181450e008cb"
}

variable "landingzones_mg_id" {
  type        = string
  description = "The landing zones management group id"
  default     = "d2d814af-620f-484c-9a12-b5e9041d742a"
}

variable "identity_mg_id" {
  type        = string
  description = "The identity management group id"
  default     = "0e095ed3-5d64-4330-a977-51425ff988f3"
}

variable "corp_mg_id" {
  type        = string
  description = "The corp management group id"
  default     = "4058ceb8-440d-4023-8b6b-2176da1bb6f0"
}

variable "online_mg_id" {
  type        = string
  description = "The online management group id"
  default     = "c55a466f-9f3e-4dee-b923-8176e53f4e22"
}

variable "sandbox_mg_id" {
  type        = string
  description = "The sandbox management group id"
  default     = "c55a466f-9f3e-4dee-b923-8176e53f4e22"
}

variable "decom_mg_id" {
  type        = string
  description = "The decomissioned management group id"
  default     = "22bb853a-90ef-4624-baa9-727591e6bb4b"
}

variable "connectivity" {
  type = map(object(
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
      ipam_prod_cidr              = optional(string, null)
      ipam_nonprod_cidr           = optional(string, null)
      ipam_sitename               = optional(string, null)
      ipam_sitecode               = optional(string, null)
      ipam_country                = optional(string, null)
    }
  ))
  default = {
    westeurope = {
      bastion_cidr                = "172.24.2.128/26"
      bastion_resource_group_id   = "/subscriptions/76bcdfe1-41b4-4c2d-9d83-4ea5feb2f55e/resourceGroups/fbd-p-euw-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-euw-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/76bcdfe1-41b4-4c2d-9d83-4ea5feb2f55e/resourceGroups/fbd-p-euw-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-euw-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-euw-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/76bcdfe1-41b4-4c2d-9d83-4ea5feb2f55e/resourceGroups/fbd-p-euw-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-euw-elz-conn-network-vnet"
      region_cidr                 = "172.24.0.0/18"
      resource_group_name         = "fbd-p-euw-elz-conn-network-rg"
      subscription_id             = "76bcdfe1-41b4-4c2d-9d83-4ea5feb2f55e"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.24.2.68"
      ipam_prod_cidr              = "172.24.0.0/19" # Secondary CIDR
      ipam_nonprod_cidr           = "172.28.48.0/20"
      ipam_sitename               = "Azure West Europe"
      ipam_sitecode               = "EUW"
      ipam_country                = "NL"
    }
    northeurope = {
      bastion_cidr                = "172.24.66.192/26"
      bastion_resource_group_id   = "/subscriptions/d2d6a26b-c8b6-4a85-b8b6-a37b38e14cee/resourceGroups/fbd-p-eun-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-eun-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/d2d6a26b-c8b6-4a85-b8b6-a37b38e14cee/resourceGroups/fbd-p-eun-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-eun-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-eun-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/d2d6a26b-c8b6-4a85-b8b6-a37b38e14cee/resourceGroups/fbd-p-eun-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-eun-elz-conn-network-vnet"
      region_cidr                 = "172.24.64.0/18"
      resource_group_name         = "fbd-p-eun-elz-conn-network-rg"
      subscription_id             = "d2d6a26b-c8b6-4a85-b8b6-a37b38e14cee"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.24.66.68"
      ipam_prod_cidr              = "172.24.64.0/19" # Secondary CIDR
      ipam_nonprod_cidr           = "172.28.112.0/20"
      ipam_sitename               = "Azure North Europe"
      ipam_sitecode               = "EUN"
      ipam_country                = "NL"
    }
    eastus = {
      bastion_cidr                = "172.23.66.128/26"
      bastion_resource_group_id   = "/subscriptions/5ca440b2-b6d9-4a6f-ba37-099cce1eb6a0/resourceGroups/fbd-p-eus-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-eus-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/5ca440b2-b6d9-4a6f-ba37-099cce1eb6a0/resourceGroups/fbd-p-eus-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-eus-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-eus-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/5ca440b2-b6d9-4a6f-ba37-099cce1eb6a0/resourceGroups/fbd-p-eus-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-eus-elz-conn-network-vnet"
      region_cidr                 = "172.23.64.0/18"
      resource_group_name         = "fbd-p-eus-elz-conn-network-rg"
      subscription_id             = "5ca440b2-b6d9-4a6f-ba37-099cce1eb6a0"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.23.66.68"
      ipam_prod_cidr              = "172.23.64.0/19" # Secondary CIDR
      ipam_nonprod_cidr           = "172.23.112.0/20"
      ipam_sitename               = "Azure East US"
      ipam_sitecode               = "EUS"
      ipam_country                = "USA" 
    }
    westus = {
      bastion_cidr                = "172.23.2.128/26"
      bastion_resource_group_id   = "/subscriptions/c2e80aa6-cab1-4c5a-b7c4-70e82be3bc1f/resourceGroups/fbd-p-wus-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-wus-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/c2e80aa6-cab1-4c5a-b7c4-70e82be3bc1f/resourceGroups/fbd-p-wus-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-wus-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-wus-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/c2e80aa6-cab1-4c5a-b7c4-70e82be3bc1f/resourceGroups/fbd-p-wus-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-wus-elz-conn-network-vnet"
      region_cidr                 = "172.23.0.0/18"
      resource_group_name         = "fbd-p-wus-elz-conn-network-rg"
      subscription_id             = "c2e80aa6-cab1-4c5a-b7c4-70e82be3bc1f"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.23.2.68"
      ipam_prod_cidr              = "172.23.0.0/19" # Secondary CIDR ""
      ipam_nonprod_cidr           = "172.23.48.0/20"
      ipam_sitename               = "Azure West US"
      ipam_sitecode               = "WUS"
      ipam_country                = "USA" 
    }
    uksouth = {
      bastion_cidr                = "172.25.2.128/26"
      bastion_resource_group_id   = "/subscriptions/ba14ab0c-bf79-4828-b7c2-4d9443245c1e/resourceGroups/fbd-p-uks-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-uks-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/ba14ab0c-bf79-4828-b7c2-4d9443245c1e/resourceGroups/fbd-p-uks-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-uks-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-uks-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/ba14ab0c-bf79-4828-b7c2-4d9443245c1e/resourceGroups/fbd-p-uks-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-uks-elz-conn-network-vnet"
      region_cidr                 = "172.25.0.0/18"
      resource_group_name         = "fbd-p-uks-elz-conn-network-rg"
      subscription_id             = "ba14ab0c-bf79-4828-b7c2-4d9443245c1e"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.25.2.68"
      ipam_prod_cidr              = "172.25.0.0/19" # Secondary CIDR "172.25.32.0/20"
      ipam_nonprod_cidr           = "172.25.32.0/20" # 172.25.48.0/20 Became full
      ipam_sitename               = "Azure UK South"
      ipam_sitecode               = "UKS"
      ipam_country                = "UK" 
    }
    ukwest = {
      bastion_cidr                = "172.25.66.128/26"
      bastion_resource_group_id   = "/subscriptions/0084ba2e-2a44-411e-9a4e-f262477bfeab/resourceGroups/fbd-p-ukw-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-ukw-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/0084ba2e-2a44-411e-9a4e-f262477bfeab/resourceGroups/fbd-p-ukw-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-ukw-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-ukw-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/0084ba2e-2a44-411e-9a4e-f262477bfeab/resourceGroups/fbd-p-ukw-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-ukw-elz-conn-network-vnet"
      region_cidr                 = "172.25.64.0/18"
      resource_group_name         = "fbd-p-ukw-elz-conn-network-rg"
      subscription_id             = "0084ba2e-2a44-411e-9a4e-f262477bfeab"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.25.66.68"
      ipam_prod_cidr              = "172.25.64.0/19" # Secondary CIDR "172.25.96.0/20"
      ipam_nonprod_cidr           = "172.25.112.0/20"
      ipam_sitename               = "Azure UK West"
      ipam_sitecode               = "UKW"
      ipam_country                = "UK" 
    }

    #GOKUL to provide details for SEA
    southeastasia = {
      bastion_cidr                = "172.24.130.128/26"
      bastion_resource_group_id   = "/subscriptions/29ad22cc-a8e8-499d-b688-d32875009587/resourceGroups/fbd-p-sea-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-sea-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/29ad22cc-a8e8-499d-b688-d32875009587/resourceGroups/fbd-p-sea-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-sea-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-sea-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/29ad22cc-a8e8-499d-b688-d32875009587/resourceGroups/fbd-p-sea-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-sea-elz-conn-network-vnet"
      region_cidr                 = "172.24.128.0/18"
      resource_group_name         = "fbd-p-sea-elz-conn-network-rg"
      subscription_id             = "29ad22cc-a8e8-499d-b688-d32875009587"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.24.130.68"
      ipam_prod_cidr              = "172.24.128.0/19"   # Secondary CIDR "172.24.160.0/20"
      ipam_nonprod_cidr           = "172.24.176.0/20"
      ipam_sitename               = "Azure Southeast Asia"
      ipam_sitecode               = "SEA"
      ipam_country                = "NL"
    }

    #PAUL to provide details for EA
    eastasia = {
      bastion_cidr                = "172.24.194.128/26"
      bastion_resource_group_id   = "/subscriptions/76bd1204-9999-4741-ae4c-61c3a8d7ea59/resourceGroups/fbd-p-ea-elz-conn-bastion-rg"
      bastion_resource_group_name = "fbd-p-ea-elz-conn-bastion-rg"
      bastion_vnet_id             = "/subscriptions/76bd1204-9999-4741-ae4c-61c3a8d7ea59/resourceGroups/fbd-p-ea-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-ea-elz-conn-network-vnet"
      bastion_vnet_name           = "fbd-p-ea-elz-conn-network-vnet"
      default_root_table_id       = null
      hub_vnet_id                 = "/subscriptions/76bd1204-9999-4741-ae4c-61c3a8d7ea59/resourceGroups/fbd-p-ea-elz-conn-network-rg/providers/Microsoft.Network/virtualNetworks/fbd-p-ea-elz-conn-network-vnet"
      region_cidr                 = "172.24.192.0/18"
      resource_group_name         = "fbd-p-ea-elz-conn-network-rg"
      subscription_id             = "76bd1204-9999-4741-ae4c-61c3a8d7ea59"
      vwan_hub_cidr               = null
      vwanhub_id                  = null
      vwanhub_name                = null
      hub_router_ip               = "172.24.194.68"
      ipam_prod_cidr              = "172.24.192.0/19"  # Secondary CIDR "172.24.224.0/20"
      ipam_nonprod_cidr           = "172.24.240.0/20"
      ipam_sitename               = "Azure East Asia "
      ipam_sitecode               = "EA"
      ipam_country                = "NL"
    }
  }
}

variable "ddos" {
  type    = string
  default = null
}

variable "management" {
  type = object(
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
  default = {
    automation = {
      westeurope = {
        account_name        = "fbd-p-euw-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-euw-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/eca3234d-cec1-41af-a4b6-b5b0d26a4053/resourceGroups/fbd-p-euw-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-euw-elz-mgmt-core-aa"
        subscription_id     = "eca3234d-cec1-41af-a4b6-b5b0d26a4053"
      }
      northeurope = {
        account_name        = "fbd-p-eun-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-eun-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/d493fe03-1ee3-49e5-a264-c75f47c17316/resourceGroups/fbd-p-eun-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-eun-elz-mgmt-core-aa"
        subscription_id     = "d493fe03-1ee3-49e5-a264-c75f47c17316"
      }
      eastus = {
        account_name        = "fbd-p-eus-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-eus-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/b57005d0-a949-43d9-80e4-69759d7e022a/resourceGroups/fbd-p-eus-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-eus-elz-mgmt-core-aa"
        subscription_id     = "b57005d0-a949-43d9-80e4-69759d7e022a"
      }
      westus = {
        account_name        = "fbd-p-wus-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-wus-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/30e83185-2ca1-4d62-ab47-bb195ca3e320/resourceGroups/fbd-p-wus-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-wus-elz-mgmt-core-aa"
        subscription_id     = "30e83185-2ca1-4d62-ab47-bb195ca3e320"
      }
      uksouth = {
        account_name        = "fbd-p-uks-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-uks-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/1cd16cd6-982f-40ea-b0b2-cf394da7ae2b/resourceGroups/fbd-p-uks-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-uks-elz-mgmt-core-aa"
        subscription_id     = "1cd16cd6-982f-40ea-b0b2-cf394da7ae2b"
      }
      ukwest = {
        account_name        = "fbd-p-ukw-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-ukw-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/0885ae3b-52b9-4dfd-9871-bd1d4e92e98a/resourceGroups/fbd-p-ukw-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-ukw-elz-mgmt-core-aa"
        subscription_id     = "0885ae3b-52b9-4dfd-9871-bd1d4e92e98a"
      }
      southeastasia = {
        account_name        = "fbd-p-sea-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-sea-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/7b764973-0cbf-4d41-b7bd-face4a0edc58/resourceGroups/fbd-p-sea-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-sea-elz-mgmt-core-aa"
        subscription_id     = "7b764973-0cbf-4d41-b7bd-face4a0edc58"
      }
      eastasia = {
        account_name        = "fbd-p-ea-elz-mgmt-core-aa"
        resource_group_name = "fbd-p-ea-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/cae2d38b-e568-44b9-bce1-2c61b7be3088/resourceGroups/fbd-p-ea-elz-mgmt-core-rg/providers/Microsoft.Automation/automationAccounts/fbd-p-ea-elz-mgmt-core-aa"
        subscription_id     = "cae2d38b-e568-44b9-bce1-2c61b7be3088"
      }
    },

    logging = {
      westeurope = {
        resource_group_name = "fbd-p-euw-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/eca3234d-cec1-41af-a4b6-b5b0d26a4053/resourceGroups/fbd-p-euw-elz-mgmt-core-rg/providers/Microsoft.OperationalInsights/workspaces/fbd-p-euw-elz-mgmt-core-law"
        subscription_id     = "eca3234d-cec1-41af-a4b6-b5b0d26a4053"
        workspace_id        = "79639e3e-8246-4629-826f-d3ed8a67aa36"
        workspace_name      = "fbd-p-euw-elz-mgmt-core-law"
        workspace_region    = "westeurope"
      }
      northeurope = {
        resource_group_name = "fbd-p-eun-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/d493fe03-1ee3-49e5-a264-c75f47c17316/resourceGroups/fbd-p-eun-elz-mgmt-core-rg/providers/Microsoft.OperationalInsights/workspaces/fbd-p-eun-elz-mgmt-core-law"
        subscription_id     = "d493fe03-1ee3-49e5-a264-c75f47c17316"
        workspace_id        = "e17c79c4-6907-47a4-bbe4-bd40565d14c8"
        workspace_name      = "fbd-p-eun-elz-mgmt-core-law"
        workspace_region    = "northeurope"
      }
      eastus = {
        resource_group_name = "fbd-p-eus-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/b57005d0-a949-43d9-80e4-69759d7e022a/resourceGroups/fbd-p-eus-elz-mgmt-core-rg/providers/Microsoft.OperationalInsights/workspaces/fbd-p-eus-elz-mgmt-core-law"
        subscription_id     = "b57005d0-a949-43d9-80e4-69759d7e022a"
        workspace_id        = "92ea86bb-f6e9-4891-9670-f5b69cd432e9"
        workspace_name      = "fbd-p-eus-elz-mgmt-core-law"
        workspace_region    = "eastus"
      }
      westus = {
        resource_group_name = "fbd-p-wus-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/30e83185-2ca1-4d62-ab47-bb195ca3e320/resourceGroups/fbd-p-wus-elz-mgmt-core-rg/providers/Microsoft.OperationalInsights/workspaces/fbd-p-wus-elz-mgmt-core-law"
        subscription_id     = "30e83185-2ca1-4d62-ab47-bb195ca3e320"
        workspace_id        = "273840ce-e3f1-4dc2-974b-05f7aca86f96"
        workspace_name      = "fbd-p-wus-elz-mgmt-core-law"
        workspace_region    = "westus"
      }
      uksouth = {
        resource_group_name = "fbd-p-uks-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/1cd16cd6-982f-40ea-b0b2-cf394da7ae2b/resourceGroups/fbd-p-uks-elz-mgmt-core-rg/providers/Microsoft.OperationalInsights/workspaces/fbd-p-uks-elz-mgmt-core-law"
        subscription_id     = "1cd16cd6-982f-40ea-b0b2-cf394da7ae2b"
        workspace_id        = "dd4ecf75-e1a9-4ba8-a883-f00be211bf43"
        workspace_name      = "fbd-p-uks-elz-mgmt-core-law"
        workspace_region    = "uksouth"
      }
      ukwest = {
        resource_group_name = "fbd-p-ukw-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/0885ae3b-52b9-4dfd-9871-bd1d4e92e98a/resourceGroups/fbd-p-ukw-elz-mgmt-core-rg/providers/Microsoft.OperationalInsights/workspaces/fbd-p-ukw-elz-mgmt-core-law"
        subscription_id     = "0885ae3b-52b9-4dfd-9871-bd1d4e92e98a"
        workspace_id        = "1cadb4f3-12f9-4471-ba93-c709545d1f8d"
        workspace_name      = "fbd-p-ukw-elz-mgmt-core-law"
        workspace_region    = "westus"
      }
      southeastasia = {
        resource_group_name = "fbd-p-sea-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/7b764973-0cbf-4d41-b7bd-face4a0edc58/resourcegroups/fbd-p-sea-elz-mgmt-core-rg/providers/microsoft.operationalinsights/workspaces/fbd-p-sea-elz-mgmt-core-law"
        subscription_id     = "7b764973-0cbf-4d41-b7bd-face4a0edc58"
        workspace_id        = "1316de01-a259-4e45-8be9-fdb6140391aa"
        workspace_name      = "fbd-p-sea-elz-mgmt-core-law"
        workspace_region    = "southeastasia"
      }
      eastasia = {
        resource_group_name = "fbd-p-ea-elz-mgmt-core-rg"
        resource_id         = "/subscriptions/cae2d38b-e568-44b9-bce1-2c61b7be3088/resourcegroups/fbd-p-ea-elz-mgmt-core-rg/providers/microsoft.operationalinsights/workspaces/fbd-p-ea-elz-mgmt-core-law"
        subscription_id     = "cae2d38b-e568-44b9-bce1-2c61b7be3088"
        workspace_id        = "9d82b6cf-d698-4edd-9a54-ff6720b4f53a"
        workspace_name      = "fbd-p-ea-elz-mgmt-core-law"
        workspace_region    = "eastasia"
      }
    }
  }
}

variable "identity" {
  type = object(
    {
      adcs = map(list(string))
    }
  )
  default = {
    adcs = {
      westeurope = ["172.24.4.4", "172.24.4.5"]
      northeurope = ["172.24.68.4", "172.24.68.5"]
      westus = ["172.23.4.4", "172.23.4.5"]
      eastus = ["172.23.68.4", "172.23.68.5"]
      uksouth = ["172.25.4.4", "172.25.4.5"]
      ukwest = ["172.25.68.4", "172.25.68.5"]
      eastasia = ["172.24.196.4", "172.24.196.5"]
      southeastasia =  ["172.24.132.4", "172.24.132.5"]
    }
  }
}

variable "billing" {
  type = object(
    {
      billing_account_name    = optional(string, null)
      billing_profile_name    = optional(string, null)
      invoice_section_name    = optional(string, null)
      enrollment_account_name = optional(string, null)
      customer_account_name   = optional(string, null)
    }
  )
  default = {
    billing_account_name    = "f08bf139-5739-4641-89ca-4c0416764243:f5f19bab-f8f2-420f-a2b7-5e20f7b84088_2019-05-31"
    billing_profile_name    = "H5AD-Z7WW-BG7-PGB"
    invoice_section_name    = "PIZP-UYTI-PJA-PGB"
    enrollment_account_name = null
    customer_account_name   = null
  }
}

variable "security_center" {
  type = object(
    {
      sccontact   = string
      scemail     = string
      sctelephone = string
    }
  )
  default = {
    sccontact   = "Cloud Alerts"
    scemail     = "$globalazuresubalerts@freshfields.com"
    sctelephone = "08452582847"
  }
}

# Within a pre-existing bootstrap we recreate what would be remote state

locals {
  core_data = {
    bastion_security_groups = { for k, i in azuread_group.tf_group_bastion_users : k =>
      {
        bastion_group_id   = i.id
        bastion_group_name = i.display_name
      } 
    }
    bastion_users_group_ids   = { for k, i in azuread_group.tf_group_bastion_users : k => i.id }
    bastion_users_group_names = { for k, i in azuread_group.tf_group_bastion_users : k => i.display_name }
    monitor_contributor_security_groups = { for k, i in azuread_group.tf_group_monitor_contributors : k =>
      {
        monitor_contributor_group_id   = i.id
        monitor_contributor_group_name = i.display_name
      }
    }
    monitor_contributor_group_ids   = { for k, i in azuread_group.tf_group_monitor_contributors : k => i.id }
    monitor_contributor_group_names = { for k, i in azuread_group.tf_group_monitor_contributors : k => i.display_name }    
    connectivity              = var.connectivity
    management                = var.management
    dns = {
      resource_group_name = var.private_dns_zone_resource_group
      subscription_id     = var.primary_connectivity_subscription_id
      zones               = { for x in data.azurerm_resources.dnszones.resources : x.name => x.id }
    }
    ddos                         = var.ddos
    appowners_role_id            = random_uuid.tf_role_appowners.result
    networkmanagement_role_id    = random_uuid.tf_role_networkmanagement.result
    securityops_role_id          = random_uuid.tf_role_securityops.result
    subowners_role_id            = random_uuid.tf_role_subscriptionowners.result
    devopsrole_role_id           = random_uuid.tf_role_devops_contributor.result
    private_dns_group_id         = try(azuread_group.tf_group_pdns_contributors[0].object_id,"")
    private_dns_group_name       = try(azuread_group.tf_group_pdns_contributors[0].display_name,"")
    identity_management_group    = var.identity_mg_id
    online_management_group      = var.online_mg_id
    corp_management_group        = var.corp_mg_id
    sandbox_management_group     = var.sandbox_mg_id
    decomission_management_group = var.decom_mg_id
    identity                     = var.identity
    billing                      = var.billing
    securitycenter               = var.security_center
  }
}
