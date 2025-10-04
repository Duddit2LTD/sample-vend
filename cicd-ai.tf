locals {
  workload_prefix_ai = "fbd-p-uks-cicd"
}

module "naming_ai" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([local.workload_prefix_ai, "aiassist"])
}

resource "azurerm_subnet" "utils_subnet" {
  # checkov:skip=CKV2_AZURE_31: Subnet gets associated with nsg later
  provider                                      = azurerm.subscription
  name                                          = "sn-utils"
  resource_group_name                           = module.subscription_resources[0].network_resource_group
  virtual_network_name                          = module.subscription_resources[0].network_vnet_name
  address_prefixes                              = ["172.24.74.16/28"]
  service_endpoints                             = ["Microsoft.Storage", "Microsoft.KeyVault"]
  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = false
}

resource "azurerm_subnet_network_security_group_association" "utils-nsg-assoc" {
  provider                  = azurerm.subscription
  subnet_id                 = azurerm_subnet.utils_subnet.id
  network_security_group_id = module.subscription_resources[0].network_security_group_id
}

resource "azurerm_subnet_route_table_association" "utils-rt-assoc" {
  # checkov:skip=CKV2_AZURE_31: Subnet gets associated with nsg later
  provider       = azurerm.subscription
  subnet_id      = azurerm_subnet.utils_subnet.id
  route_table_id = module.subscription_resources[0].network_route_table_id
}

resource "azurerm_resource_group" "ai" {
  depends_on = [module.subscription]
  provider   = azurerm.subscription
  name       = module.naming_ai.resource_group.name
  location   = "uksouth" # Won't permit openai cog in euro regions 
  tags = merge(
    var.tags,
    {
      "description" = "AI assistant components for ${local.workload_prefix_ai}",
      "component"   = "${local.workload_prefix_ai}"
  })
}

resource "time_offset" "expiration_days" {
  offset_days = 90
}

resource "azapi_resource_action" "keyvault_ai_key" {
  type        = "Microsoft.KeyVault/vaults/keys@2022-07-01"
  resource_id = "${module.subscription_resources[0].keyvault_id}/keys/cmk-ai"
  method      = "PUT"
  body = jsonencode({
    properties = {
      attributes = {
        enabled    = true
        exp        = time_offset.expiration_days.unix
        exportable = false
        nbf        = 0
      }
      curveName = "P-384"
      keyOps = [
        "decrypt",
        "encrypt",
        "sign",
        "unwrapKey",
        "verify",
        "wrapKey"
      ]
      keySize = 2048
      kty     = lower(var.keyvault_sku) == "standard" ? "RSA" : "RSA-HSM"
      rotationPolicy = {
        lifetimeActions = [
          {
            action = {
              type = "Rotate"
            }
            trigger = {
              timeAfterCreate  = "P53D"
              timeBeforeExpiry = null
            }
          },
          {
            action = {
              type = "Notify"
            }
            trigger = {
              timeAfterCreate  = null
              timeBeforeExpiry = "P7D"
            }
          }
        ],
        attributes = {
          expiryTime = "P60D"
        }
      }
    }
  })
}

data "azurerm_key_vault_key" "openai" {
  provider     = azurerm.subscription
  depends_on   = [azapi_resource_action.keyvault_ai_key]
  name         = "cmk-ai"
  key_vault_id = module.subscription_resources[0].keyvault_id
}

resource "azurerm_user_assigned_identity" "openai" {
  provider            = azurerm.subscription
  location            = azurerm_resource_group.ai.location
  resource_group_name = azurerm_resource_group.ai.name
  name                = "fbd-p-uks-cicd-aiassist-umi"
  tags = merge(
    var.tags,
    {
      "description" = "AI assistant components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })    
}

resource "azurerm_cognitive_account" "openai" {
  # checkov:skip=CKV_AZURE_247: False positive
  # checkov:skip=CKV_AZURE_236: Needed
  # checkov:skip=CKV2_AZURE_22: Picked up in next resource
  provider                           = azurerm.subscription
  depends_on                         = [azapi_resource_action.keyvault_ai_key]
  name                               = "fbd-p-uks-cicd-aiassist-ai"
  custom_subdomain_name              = "fbd-p-uks-cicd-aiassist-ai"
  dynamic_throttling_enabled         = false
  location                           = azurerm_resource_group.ai.location
  resource_group_name                = azurerm_resource_group.ai.name
  kind                               = "OpenAI"
  sku_name                           = "S0"
  public_network_access_enabled      = false
  outbound_network_access_restricted = false
  local_auth_enabled                 = true

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.openai.id]
  }

  network_acls {
    default_action = "Allow"
    ip_rules       = []
  }

  lifecycle {
    ignore_changes = [
      tags
    ]
  }
  tags = merge(
    var.tags,
    {
      "description" = "AI assistant components for ${local.workload_prefix_ai}",
      "component"   = "${local.workload_prefix_ai}"
  })
}

resource "azurerm_role_assignment" "ai_keyvault_rbac" {
  scope                = module.subscription_resources[0].keyvault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.openai.principal_id
}

# resource "azurerm_cognitive_account_customer_managed_key" "openai" {
#   provider             = azurerm.subscription
#   depends_on           = [azurerm_role_assignment.ai_keyvault_rbac]
#   cognitive_account_id = azurerm_cognitive_account.openai.id
#   key_vault_key_id     = data.azurerm_key_vault_key.openai.id
#   identity_client_id   = azurerm_user_assigned_identity.openai.client_id
# }

resource "azurerm_private_endpoint" "ai-pep" {
  provider            = azurerm.subscription
  name                = "${azurerm_cognitive_account.openai.name}-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.ai.name
  subnet_id           = azurerm_subnet.utils_subnet.id

  private_service_connection {
    name                           = "${azurerm_cognitive_account.openai.name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_cognitive_account.openai.id
    subresource_names              = ["account"]
  }
  dynamic "private_dns_zone_group" {
    for_each = [for k, v in local.core_data.dns.zones : v if k == "privatelink.openai.azure.com"]
    content {
      name                 = "default"
      private_dns_zone_ids = [private_dns_zone_group.value]
    }
  }
  tags = merge(
    var.tags,
    {
      "description" = "AI components for ${local.workload_prefix_ai}",
      "component"   = "${local.workload_prefix_ai}"
  })
}

resource "azurerm_cognitive_deployment" "models" {
  for_each = {
    "gpt-4o-mini" = {name = "gpt-4o-mini", ktpm = 50}
  }
  name                 = each.key
  cognitive_account_id = azurerm_cognitive_account.openai.id
  version_upgrade_option = "OnceNewDefaultVersionAvailable"
  model {
    format  = "OpenAI"
    name    = each.value.name
  }

  scale {
    type = "GlobalStandard"
    capacity = each.value.ktpm
  }
}
