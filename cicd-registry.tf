locals {
  workload_prefix_registry = "fbd-p-eun-cicd"
  url                      = "tfregistry.freshfieldsbruckhaus.com"
  parent                   = "freshfieldsbruckhaus.com"
}

data "azurerm_location" "location" {
  location = module.region.location
}

module "naming_registry" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([local.workload_prefix_registry, "registry"])
}

resource "azurerm_subnet" "registry_subnet" {
  # checkov:skip=CKV2_AZURE_31: Subnet gets associated with nsg later
  provider             = azurerm.subscription
  name                 = "sn-registry"
  resource_group_name  = module.subscription_resources[0].network_resource_group
  virtual_network_name = module.subscription_resources[0].network_vnet_name
  address_prefixes     = ["172.24.74.32/27"]
  service_endpoints    = ["Microsoft.Storage", "Microsoft.KeyVault"]
  delegation {
    name = "Microsoft.App.environments"
    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
  private_endpoint_network_policies             = "Disabled"
  private_link_service_network_policies_enabled = false
}

resource "azurerm_subnet_network_security_group_association" "registry-nsg-assoc" {
  provider                  = azurerm.subscription
  subnet_id                 = azurerm_subnet.registry_subnet.id
  network_security_group_id = module.subscription_resources[0].network_security_group_id
}

resource "azurerm_subnet_route_table_association" "registry-rt-assoc" {
  # checkov:skip=CKV2_AZURE_31: Subnet gets associated with nsg later
  provider       = azurerm.subscription
  subnet_id      = azurerm_subnet.registry_subnet.id
  route_table_id = module.subscription_resources[0].network_route_table_id
}

resource "azurerm_resource_group" "registry" {
  provider   = azurerm.subscription
  depends_on = [module.subscription]
  name       = module.naming_registry.resource_group.name
  location   = var.location
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })
}

resource "azurerm_user_assigned_identity" "registry" {
  provider            = azurerm.subscription
  location            = azurerm_resource_group.registry.location
  resource_group_name = azurerm_resource_group.registry.name
  name                = "fbd-p-eun-cicd-registry-umi"
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })  
}

resource "azurerm_storage_account" "registry" {
  # checkov:skip=CKV_AZURE_206: Not required for flow logs storage
  # checkov:skip=CKV2_AZURE_1: User has the option to setup CMK, but its patched onto the resource
  # checkov:skip=CKV2_AZURE_33: Storage account gets pep later    
  # checkov:skip=CKV2_AZURE_38: We don't need soft delete on a diagnostic storage account
  # checkov:skip=CKV_AZURE_244: False positive
  # checkov:skip=CKV_AZURE_33: Not possible without data plane
  # checkov:skip=CKV2_AZURE_40: Ignored - is required by this app
  # checkov:skip=CKV2_AZURE_41: SAS keys not used
  provider                          = azurerm.subscription
  name                              = replace(module.naming_registry.storage_account.name_unique, "-", "")
  resource_group_name               = azurerm_resource_group.registry.name
  location                          = azurerm_resource_group.registry.location
  account_kind                      = "StorageV2"
  account_tier                      = "Standard"
  account_replication_type          = length(data.azurerm_location.location.zone_mappings) > 1 ? "GZRS" : "GRS"
  access_tier                       = "Hot"
  https_traffic_only_enabled        = true
  default_to_oauth_authentication   = true
  min_tls_version                   = "TLS1_2"
  public_network_access_enabled     = false
  allow_nested_items_to_be_public   = false
  is_hns_enabled                    = false
  nfsv3_enabled                     = false
  infrastructure_encryption_enabled = true
  sftp_enabled                      = false
  shared_access_key_enabled         = true # required for the platform to operate.
  # queue_properties {
  #   logging {
  #     delete                = true
  #     read                  = true
  #     write                 = true
  #     version               = "1.0"
  #     retention_policy_days = 10
  #   }
  #   hour_metrics {
  #     enabled               = true
  #     include_apis          = true
  #     version               = "1.0"
  #     retention_policy_days = 10
  #   }
  #   minute_metrics {
  #     enabled               = true
  #     include_apis          = true
  #     version               = "1.0"
  #     retention_policy_days = 10
  #   }
  # }
  identity {
    type = "SystemAssigned"
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices", "Logging", "Metrics"]
  }
  tags = merge(var.tags,
    {
      "description" = "Storage storage for terraform registry",
      "component"   = "Terraform Registry"
  })
  lifecycle {
    ignore_changes = [customer_managed_key]
  }
}

data "azapi_resource_id" "storage" {
  type      = "Microsoft.Storage/storageAccounts/blobServices@2021-06-22"
  name      = "default"
  parent_id = azurerm_storage_account.registry.id
}

resource "azapi_resource" "registrycontainer" {
  type      = "Microsoft.Storage/storageAccounts/blobServices/containers@2022-09-01"
  name      = "registry"
  parent_id = data.azapi_resource_id.storage.resource_id
  body = jsonencode({
    properties = {
      immutableStorageWithVersioning = {
        enabled = false
      }
      metadata     = {}
      publicAccess = "None"
    }
  })
}

resource "azurerm_private_endpoint" "registry_storage_pep" {
  provider            = azurerm.subscription
  name                = "${azurerm_storage_account.registry.name}-pep"
  resource_group_name = azurerm_resource_group.registry.name
  location            = azurerm_resource_group.registry.location
  subnet_id           = azurerm_subnet.utils_subnet.id

  private_service_connection {
    name                           = "psc-${azurerm_storage_account.registry.name}"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_storage_account.registry.id
    subresource_names              = ["blob"]
  }

  private_dns_zone_group {
    name                 = "blob"
    private_dns_zone_ids = [lookup(local.core_data.dns.zones, "privatelink.blob.core.windows.net")]
  }
  tags = merge(
    var.tags,
    {
      "description" = "Private endpoint for storage account utilised for terraform registry storage",
      "component"   = "Terraform Registry"
  })
}

resource "azurerm_role_assignment" "registry_storage_keyvault_rbac" {
  provider             = azurerm.subscription
  scope                = "${module.subscription_resources[0].keyvault_id}/keys/${module.subscription_resources[0].storage_cmk_key_name}"
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_storage_account.registry.identity[0].principal_id
}

resource "azurerm_storage_account_customer_managed_key" "storage_cmk" {
  depends_on         = [azurerm_role_assignment.registry_storage_keyvault_rbac, azurerm_private_endpoint.registry_storage_pep]
  provider           = azurerm.subscription
  storage_account_id = azurerm_storage_account.registry.id
  key_vault_id       = module.subscription_resources[0].keyvault_id
  key_name           = module.subscription_resources[0].storage_cmk_key_name
}

resource "azapi_resource_action" "keyvault_reg_key" {
  type        = "Microsoft.KeyVault/vaults/keys@2022-07-01"
  resource_id = "${module.subscription_resources[0].keyvault_id}/keys/cmk-tfreg"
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

resource "azurerm_role_assignment" "registry_keyvault_rbac" {
  depends_on           = [azapi_resource_action.keyvault_reg_key]
  provider             = azurerm.subscription
  scope                = "${module.subscription_resources[0].keyvault_id}/keys/cmk-tfreg"
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.registry.principal_id
}

resource "azurerm_cosmosdb_account" "registry" {
  # checkov:skip=CKV_AZURE_132: Required for tapir
  # checkov:skip=CKV_AZURE_140: Required for tapir
  provider                           = azurerm.subscription
  depends_on                         = [azurerm_role_assignment.registry_keyvault_rbac]
  name                               = module.naming_registry.cosmosdb_account.name
  location                           = azurerm_resource_group.registry.location
  resource_group_name                = azurerm_resource_group.registry.name
  public_network_access_enabled      = false
  offer_type                         = "Standard"
  kind                               = "GlobalDocumentDB"
  default_identity_type              = join("=", ["UserAssignedIdentity", azurerm_user_assigned_identity.registry.id])
  local_authentication_disabled      = false # Tapir needs it.
  multiple_write_locations_enabled   = false
  automatic_failover_enabled         = true
  access_key_metadata_writes_enabled = true # Tapir needs it.
  key_vault_key_id                   = "${module.subscription_resources[0].keyvault_uri}keys/cmk-tfreg"

  backup {
    type = "Continuous"
  }

  identity {
    type         = "SystemAssigned, UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.registry.id]
  }

  consistency_policy {
    consistency_level = "Session"
  }

  dynamic "geo_location" {
    for_each = {
      primary   = { location = azurerm_resource_group.registry.location, failover_priority = 0, zonal = false }, # EUN has capacity issues for zones
      secondary = { location = "uksouth", failover_priority = 1, zonal = true }
    }
    content {
      location          = geo_location.value.location
      failover_priority = geo_location.value.failover_priority
      zone_redundant    = geo_location.value.zonal
    }
  }

  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })
}

# CosmosDB Database
resource "azurerm_cosmosdb_sql_database" "db" {
  provider            = azurerm.subscription
  depends_on          = [azurerm_role_assignment.registry_keyvault_rbac]
  name                = "tapir"
  resource_group_name = azurerm_resource_group.registry.name
  account_name        = azurerm_cosmosdb_account.registry.name
}

resource "azurerm_private_endpoint" "registrydb-pep" {
  provider            = azurerm.subscription
  name                = "${azurerm_cosmosdb_account.registry.name}-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.registry.name
  subnet_id           = azurerm_subnet.utils_subnet.id

  private_service_connection {
    name                           = "${azurerm_cosmosdb_account.registry.name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_cosmosdb_account.registry.id
    subresource_names              = ["Sql"]
  }
  dynamic "private_dns_zone_group" {
    for_each = [for k, v in local.core_data.dns.zones : v if k == "privatelink.documents.azure.com"]
    content {
      name                 = "default"
      private_dns_zone_ids = [private_dns_zone_group.value]
    }
  }
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })
}

data "azurerm_key_vault_key" "registry" {
  provider     = azurerm.subscription
  depends_on   = [azapi_resource_action.keyvault_reg_key]
  name         = "cmk-tfreg"
  key_vault_id = module.subscription_resources[0].keyvault_id
}

resource "azurerm_container_registry" "registry" {
  # checkov:skip=CKV_AZURE_139: Secured with pep, and access for trusted needed for tasks
  # checkov:skip=CKV_AZURE_164: Invalid detection
  # checkov:skip=CKV_AZURE_165: Invalid detection
  # checkov:skip=CKV_AZURE_166: Invalid detection
  # checkov:skip=CKV_AZURE_167: Invalid detection
  # checkov:skip=CKV_AZURE_233: Invalid detection
  # checkov:skip=CKV_AZURE_237: Invalid detection
  # checkov:skip=CKV2_AZURE_31: Invalid detection
  provider                      = azurerm.subscription
  name                          = "fbdeuncicdacr01"
  location                      = azurerm_resource_group.registry.location
  resource_group_name           = azurerm_resource_group.registry.name
  sku                           = "Premium"
  admin_enabled                 = false
  public_network_access_enabled = true
  network_rule_bypass_option    = "AzureServices"
  quarantine_policy_enabled     = false
  zone_redundancy_enabled       = true
  # Cost reduction, sticking to single region
  # dynamic "georeplications" {
  #   for_each = {
  #     uksouth = { location = "uksouth", zonal = true }
  #   }
  #   content {
  #     location                = georeplications.value.location
  #     zone_redundancy_enabled = georeplications.value.zonal
  #   }
  # }
  identity {
    type = "UserAssigned"
    identity_ids = [
      azurerm_user_assigned_identity.registry.id
    ]
  }
  encryption {
    enabled            = true
    key_vault_key_id   = data.azurerm_key_vault_key.registry.versionless_id
    identity_client_id = azurerm_user_assigned_identity.registry.client_id
  }
  network_rule_set {
    default_action = "Deny"
  }
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })
}

resource "azurerm_role_assignment" "registryrbac" {
  principal_id                     = azurerm_user_assigned_identity.registry.principal_id
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.registry.id
  skip_service_principal_aad_check = true
}

resource "azurerm_private_endpoint" "registryacr-pep" {
  provider            = azurerm.subscription
  name                = "${azurerm_container_registry.registry.name}-pep"
  location            = var.location
  resource_group_name = azurerm_resource_group.registry.name
  subnet_id           = azurerm_subnet.utils_subnet.id

  private_service_connection {
    name                           = "${azurerm_container_registry.registry.name}-psc"
    is_manual_connection           = false
    private_connection_resource_id = azurerm_container_registry.registry.id
    subresource_names              = ["registry"]
  }
  dynamic "private_dns_zone_group" {
    for_each = [for k, v in local.core_data.dns.zones : v if k == "privatelink.azurecr.io"]
    content {
      name                 = "default"
      private_dns_zone_ids = [private_dns_zone_group.value]
    }
  }
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry ACR for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })
}

# resource "azurerm_container_registry_task" "registry" {
#   depends_on            = [azurerm_private_endpoint.registryacr-pep]
#   name                  = "registry-build-tsk"
#   container_registry_id = azurerm_container_registry.registry.id
#   platform {
#     os = "Linux"
#   }
#   docker_step {
#     dockerfile_path      = "Dockerfile"
#     context_access_token = "none"
#     context_path         = "https://github.com/PacoVK/tapir#main"
#     image_names          = ["registry:latest"]
#     push_enabled         = true
#     cache_enabled        = true
#   }
#   identity {
#     type = "UserAssigned"
#     identity_ids = [azurerm_user_assigned_identity.registry.id]
#   }
# }

# resource "azurerm_container_registry_task_schedule_run_now" "registry" {
#   container_registry_task_id = azurerm_container_registry_task.registry.id
# }

resource "azurerm_container_app_environment" "registry" {
  provider                           = azurerm.subscription
  name                               = "${local.workload_prefix_registry}-tfregistry"
  resource_group_name                = azurerm_resource_group.registry.name
  location                           = azurerm_resource_group.registry.location
  infrastructure_subnet_id           = azurerm_subnet.registry_subnet.id
  infrastructure_resource_group_name = replace(azurerm_resource_group.registry.name, "-rg", "-infra-rg")
  internal_load_balancer_enabled     = true
  zone_redundancy_enabled            = true
  workload_profile {
    name                  = "Workload"
    workload_profile_type = "D4"
    minimum_count         = 1
    maximum_count         = 1
  }
  log_analytics_workspace_id = local.core_data.management.logging[var.location].resource_id
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })  
}

data "azurerm_key_vault_certificate" "registry" {
  provider     = azurerm.subscription
  name         = "tfreg"
  key_vault_id = module.subscription_resources[0].keyvault_id
}

data "azurerm_log_analytics_workspace" "law" {
  provider            = azurerm.man
  name                = local.core_data.management.logging[var.location].workspace_name
  resource_group_name = local.core_data.management.logging[var.location].resource_group_name
}

resource "azapi_update_resource" "registry-id" {
  type        = "Microsoft.App/managedEnvironments@2024-10-02-preview"
  resource_id = azurerm_container_app_environment.registry.id
  body = jsonencode({
    identity = {
      type = "SystemAssigned, UserAssigned"
      userAssignedIdentities = {
        "${azurerm_user_assigned_identity.registry.id}" = {},
      }
    }
    properties = {
      appLogsConfiguration = {
        destination = "log-analytics"
        logAnalyticsConfiguration = {
          customerId         = local.core_data.management.logging[var.location].workspace_id
          dynamicJsonColumns = false
          sharedKey          = data.azurerm_log_analytics_workspace.law.primary_shared_key
        }
      }
    }
  })
}

resource "gpg_private_key" "secure_key" {
  name     = "Freshfields Terraform"
  email    = "terraform@freshfields.com"
  rsa_bits = 4096
}

resource "azurerm_key_vault_secret" "gpgprivkey" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-gpgpriv"
  value           = base64encode(gpg_private_key.secure_key.private_key)
  content_type    = "Terraform Registry GPG Key"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "gpgpubkey" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-gpgpub"
  value           = base64encode(gpg_private_key.secure_key.public_key)
  content_type    = "Terraform Registry GPG Key"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "gpgfinger" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-gpgfinger"
  value           = base64encode(gpg_private_key.secure_key.fingerprint)
  content_type    = "Terraform Registry GPG Fingerprint"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "storageconnection" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-storageconnection"
  value           = azurerm_storage_account.registry.primary_connection_string
  content_type    = "Terraform Registry Storage Connection String"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "dbkey" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-dbkey"
  value           = azurerm_cosmosdb_account.registry.primary_key
  content_type    = "Terraform Registry App Id"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azuread_application_registration" "registry" {
  display_name                           = "Terraform Registry"
  description                            = "FBD Terraform Registry Application"
  sign_in_audience                       = "AzureADMyOrg"
  implicit_access_token_issuance_enabled = true
  implicit_id_token_issuance_enabled     = true
}

data "azuread_users" "appowners" {
  user_principal_names = ["a-jakelly@freshfields.com", "a-bmcbride@freshfields.com", "a-pajones@freshfields.com"]
}

resource "azuread_application_owner" "registry_owners_cloudops" {
  for_each = toset(data.azuread_users.appowners.users.*.object_id)
  application_id  = azuread_application_registration.registry.id
  owner_object_id = each.value
}

resource "azuread_application_identifier_uri" "registry" {
  application_id = azuread_application_registration.registry.id
  identifier_uri = "https://${local.url}"
}

resource "random_uuid" "registry_admins" {}

resource "azuread_application_app_role" "registry_admins" {
  application_id = azuread_application_registration.registry.id
  role_id        = random_uuid.registry_admins.id

  allowed_member_types = ["User"]
  description          = "Administrators"
  display_name         = "Admin"
  value                = "admin"
}

resource "random_uuid" "registry_users" {}

resource "azuread_application_app_role" "registry_users" {
  application_id = azuread_application_registration.registry.id
  role_id        = random_uuid.registry_users.id

  allowed_member_types = ["User"]
  description          = "Users"
  display_name         = "User"
  value                = "user"
}

resource "azuread_application_redirect_uris" "registry" {
  application_id = azuread_application_registration.registry.id
  type           = "Web"

  redirect_uris = [
    "https://${local.url}/",
    "https://${local.url}/management",
    "https://${local.url}/providers",
    "https://${split(".", local.url)[0]}/",
    "https://${split(".", local.url)[0]}/management",
    "https://${split(".", local.url)[0]}/providers",
  ]
}

resource "time_rotating" "registry" {
  rotation_days = 730
}

resource "azuread_application_password" "registry" {
  application_id = azuread_application_registration.registry.id
  rotate_when_changed = {
    rotation = time_rotating.registry.id
  }
}

resource "azurerm_key_vault_secret" "appid" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-appid"
  value           = azuread_application_registration.registry.client_id
  content_type    = "Terraform Registry App Id"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_key_vault_secret" "appsecret" {
  provider        = azurerm.subscription
  key_vault_id    = module.subscription_resources[0].keyvault_id
  name            = "tfreg-appsecret"
  value           = azuread_application_password.registry.value
  content_type    = "Terraform Registry App Secret"
  expiration_date = timeadd(timestamp(), "87600h")
  lifecycle { ignore_changes = [expiration_date] }
}

resource "azurerm_role_assignment" "registry_kvsecrets_rbac" {
  provider             = azurerm.subscription
  scope                = module.subscription_resources[0].keyvault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.registry.principal_id
}

resource "azurerm_container_app" "registry" {
  depends_on                   = [azurerm_role_assignment.registryrbac, azapi_update_resource.registry-id]
  provider                     = azurerm.subscription
  name                         = "tfregistry"
  container_app_environment_id = azurerm_container_app_environment.registry.id
  resource_group_name          = azurerm_resource_group.registry.name
  revision_mode                = "Single"

  ingress {
    target_port      = 8080
    external_enabled = true

    traffic_weight {
      label           = "tapir"
      percentage      = 100
      latest_revision = true
    }
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.registry.id]
  }

  registry {
    server   = azurerm_container_registry.registry.login_server
    identity = azurerm_user_assigned_identity.registry.id
  }

  secret {
    name                = azurerm_key_vault_secret.storageconnection.name
    key_vault_secret_id = azurerm_key_vault_secret.storageconnection.id
    identity            = azurerm_user_assigned_identity.registry.id
  }

  secret {
    name                = azurerm_key_vault_secret.dbkey.name
    key_vault_secret_id = azurerm_key_vault_secret.dbkey.id
    identity            = azurerm_user_assigned_identity.registry.id
  }

  secret {
    name                = azurerm_key_vault_secret.appid.name
    key_vault_secret_id = azurerm_key_vault_secret.appid.id
    identity            = azurerm_user_assigned_identity.registry.id
  }

  secret {
    name                = azurerm_key_vault_secret.appsecret.name
    key_vault_secret_id = azurerm_key_vault_secret.appsecret.id
    identity            = azurerm_user_assigned_identity.registry.id
  }

  secret {
    name                = azurerm_key_vault_secret.gpgfinger.name
    key_vault_secret_id = azurerm_key_vault_secret.gpgfinger.id
    identity            = azurerm_user_assigned_identity.registry.id
  }

  secret {
    name                = azurerm_key_vault_secret.gpgpubkey.name
    key_vault_secret_id = azurerm_key_vault_secret.gpgpubkey.id
    identity            = azurerm_user_assigned_identity.registry.id
  }

  template {

    max_replicas = 1
    min_replicas = 1

    container {
      name   = "tapir"
      image  = "${azurerm_container_registry.registry.login_server}/tapir:latest"
      cpu    = 2
      memory = "4Gi"

      env {
        name  = "BACKEND_CONFIG"
        value = "cosmosdb"
      }

      env {
        name        = "BACKEND_AZURE_MASTER_KEY"
        secret_name = azurerm_key_vault_secret.dbkey.name
      }

      env {
        name  = "BACKEND_AZURE_ENDPOINT"
        value = azurerm_cosmosdb_account.registry.endpoint
      }

      env {
        name  = "STORAGE_CONFIG"
        value = "azureBlob"
      }

      env {
        name  = "AZURE_BLOB_CONNECTION_STRING"
        secret_name = azurerm_key_vault_secret.storageconnection.name
      }

      env {
        name = "AZURE_BLOB_CONTAINER_NAME"
        value = "registry"
      }

      env {
        name = "REGISTRY_HOSTNAME"
        value = local.url
      }

      env {
        name  = "STORAGE_ACCESS_SESSION_DURATION"
        value = 60
      }

      # https://github.com/PacoVK/tapir/issues/379
      env {
        name  = "QUARKUS_OIDC_PROVIDER"
        value = "microsoft"
      }

      env {
        name  = "QUARKUS_OIDC_TOKEN_CUSTOMIZER_NAME"
        value = "azure-access-token-customizer"
      }

      #  Azure AD stores app roles in a claim called /roles, not Quarkus default of /groups
      env {
        name  = "QUARKUS_OIDC_ROLES_ROLE_CLAIM_PATH"
        value = "roles"
      }

      env {
        name  = "QUARKUS_OIDC_ROLES_SOURCE"
        value = "idtoken"
      }

      env {
        name  = "QUARKUS_OIDC_AUTHENTICATION_FORCE_REDIRECT_HTTPS_SCHEME"
        value = true
      }

      env {
        name  = "QUARKUS_HTTP_CORS_ORIGINS"
        value = "*" # Recommend injecting your URL here
      }

      env {
        name  = "AUTH_ENDPOINT"
        value = "https://login.microsoftonline.com/${data.azuread_client_config.current.tenant_id}/v2.0"
      }

      env {
        name        = "AUTH_CLIENT_ID"
        secret_name = azurerm_key_vault_secret.appid.name
      }

      env {
        name        = "AUTH_CLIENT_SECRET"
        secret_name = azurerm_key_vault_secret.appsecret.name
      }

      env {
        name        = "REGISTRY_GPG_KEYS_0__ID"
        secret_name = azurerm_key_vault_secret.gpgfinger.name
      }

      env {
        name        = "REGISTRY_GPG_KEYS_0__ASCII_ARMOR"
        secret_name = azurerm_key_vault_secret.gpgpubkey.name
      }

    }
  }
  tags = merge(
    var.tags,
    {
      "description" = "Terraform Registry components for ${local.workload_prefix_registry}",
      "component"   = "${local.workload_prefix_registry}"
  })  
}
