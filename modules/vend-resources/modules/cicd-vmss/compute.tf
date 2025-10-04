resource "time_offset" "expiration_days" {
  offset_days = 90
}

# Create a private key for the resource
resource "tls_private_key" "cicd_sshkey" {
  count     = var.ostype == "Linux" ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Stash the private key in the keyvault
resource "azapi_resource_action" "cicd_sshkey_secret" {
  count       = var.ostype == "Linux" ? 1 : 0
  type        = "Microsoft.KeyVault/vaults/secrets@2022-07-01"
  resource_id = "${var.keyvault_id}/secrets/privkey-${module.naming_cicd.linux_virtual_machine_scale_set.name}"
  method      = "PUT"
  body = jsonencode({
    properties = {
      attributes = {
        enabled = true
        exp     = time_offset.expiration_days.unix
        nbf     = 0
      }
      contentType = "text/plain"
      value       = "${tls_private_key.cicd_sshkey[0].private_key_openssh}"
    }
  })
}

# Store the public key in Azure alongside the resource
resource "azurerm_ssh_public_key" "cicd_pubkey" {
  count               = var.ostype == "Linux" ? 1 : 0
  name                = "sshkey-${module.naming_cicd.linux_virtual_machine_scale_set.name}"
  location            = module.region.location
  resource_group_name = var.resource_group_name
  public_key          = tls_private_key.cicd_sshkey[0].public_key_openssh
  tags = merge(
    var.tags,
    {
      "description" = "Virtual Machine Scale Set key",
      "component"   = "${var.name_prefix}"
  })  
}

resource "random_password" "cicdpwd" {
  count            = var.ostype == "Windows" ? 1 : 0
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Stash the random password in the keyvault
resource "azapi_resource_action" "tf_vm_cicd_pwdsecret" {
  count       = var.ostype == "Windows" ? 1 : 0
  type        = "Microsoft.KeyVault/vaults/secrets@2022-07-01"
  resource_id = "${var.keyvault_id}/secrets/${module.naming_cicd.linux_virtual_machine_scale_set.name}"
  method      = "PUT"
  body = jsonencode({
    properties = {
      attributes = {
        enabled = true
        exp     = time_offset.expiration_days.unix
        nbf     = 0
      }
      contentType = "text/plain"
      value       = "${random_password.cicdpwd[0].result}"
    }
  })
}

resource "azurerm_windows_virtual_machine_scale_set" "tf_cicdpool_win" {
  count                      = var.ostype == "Windows" ? 1 : 0
  name                       = module.naming_cicd.linux_virtual_machine_scale_set.name
  resource_group_name        = var.resource_group_name
  location                   = module.region.location
  sku                        = var.sku
  instances                  = 0
  admin_username             = var.adminuser
  admin_password             = random_password.cicdpwd[0].result
  computer_name_prefix       = "${lower(var.name_prefix)}ci"
  single_placement_group     = false
  secure_boot_enabled        = true
  encryption_at_host_enabled = true
  timezone                   = "UTC"
  overprovision              = false
  zone_balance               = lower(module.region.location_cli)!="westeurope" && length(data.azurerm_location.location.zone_mappings) > 1
  zones                      = lower(module.region.location_cli)!="westeurope" ? [for x in data.azurerm_location.location.zone_mappings : x.logical_zone] : null
  boot_diagnostics {
    storage_account_uri = null
  }

  upgrade_mode = "Automatic"
  automatic_os_upgrade_policy {
    disable_automatic_rollback  = false
    enable_automatic_os_upgrade = false
  }

  source_image_id = var.source_image_id

  dynamic "source_image_reference" {
    for_each = var.source_image_id == null ? ["fake"] : []
    content {
      publisher = var.source_image_reference.publisher
      offer     = var.source_image_reference.offer
      sku       = var.source_image_reference.sku
      version   = var.source_image_reference.version
    }
  }

  os_disk {
    storage_account_type   = "StandardSSD_LRS"
    caching                = "ReadWrite"
    disk_encryption_set_id = var.des_id
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [var.umi_id]
  }

  network_interface {
    name    = "${module.naming_cicd.linux_virtual_machine_scale_set.name}-vnic"
    primary = true
    ip_configuration {
      name                           = "${module.naming_cicd.linux_virtual_machine_scale_set.name}-ipconfig"
      primary                        = true
      subnet_id                      = var.subnet_id
      application_security_group_ids = var.asg_ids
    }
  }
  tags = merge(
    var.tags,
    {
      "description" = "Virtual Machine Scale Set used for cicd operations.",
      "component"   = "${var.name_prefix}"
  })

  lifecycle {
    ignore_changes = [
      tags["__AzureDevOpsElasticPool"], tags["__AzureDevOpsElasticPoolTimeStamp"], instances, zones, zone_balance
    ]
  }
}

resource "azurerm_linux_virtual_machine_scale_set" "tf_cicdpool_linux" {
  count                           = var.ostype == "Linux" ? 1 : 0
  name                            = module.naming_cicd.linux_virtual_machine_scale_set.name
  resource_group_name             = var.resource_group_name
  location                        = module.region.location
  sku                             = var.sku
  instances                       = 0
  admin_username                  = var.adminuser
  disable_password_authentication = true
  computer_name_prefix            = "${lower(var.name_prefix)}ci"
  single_placement_group          = false
  encryption_at_host_enabled      = true
  overprovision                   = false
  zone_balance                    = length(data.azurerm_location.location.zone_mappings) > 1
  zones                           = [for x in data.azurerm_location.location.zone_mappings : x.logical_zone]
  admin_ssh_key {
    username   = var.adminuser
    public_key = tls_private_key.cicd_sshkey[0].public_key_openssh
  }

  boot_diagnostics {
    storage_account_uri = null
  }

  upgrade_mode = "Automatic"
  automatic_os_upgrade_policy {
    disable_automatic_rollback  = false
    enable_automatic_os_upgrade = false
  }

  source_image_id = var.source_image_id

  dynamic "source_image_reference" {
    for_each = var.source_image_id == null ? ["fake"] : []
    content {
      publisher = var.source_image_reference.publisher
      offer     = var.source_image_reference.offer
      sku       = var.source_image_reference.sku
      version   = var.source_image_reference.version
    }
  }

  os_disk {
    storage_account_type   = "StandardSSD_LRS"
    caching                = "ReadWrite"
    disk_encryption_set_id = var.des_id
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [var.umi_id]
  }

  network_interface {
    name    = "${module.naming_cicd.linux_virtual_machine_scale_set.name}-vnic"
    primary = true
    ip_configuration {
      name                           = "${module.naming_cicd.linux_virtual_machine_scale_set.name}-ipconfig"
      primary                        = true
      subnet_id                      = var.subnet_id
      application_security_group_ids = var.asg_ids
    }
  }

  tags = merge(
    var.tags,
    {
      "description" = "Virtual Machine Scale Set used for cicd operations.",
      "component"   = "${var.name_prefix}"
  })

  lifecycle {
    ignore_changes = [
      tags["__AzureDevOpsElasticPool"], tags["__AzureDevOpsElasticPoolTimeStamp"], instances, zones, zone_balance
    ]
  }
}

locals {
  setupcommand = var.setup_command == null && var.source_image_id == null ? var.ostype == "Linux" ? "./setup.sh" : "powershell -ExecutionPolicy Unrestricted -File .\\setup.ps1" : var.setup_command
  setupblobs = concat([for blob in azurerm_storage_blob.module_blobs : blob.url], [for blob in azurerm_storage_blob.deployment_blobs : blob.url], var.setup_blobs)
}

# Used Azapi because ADO inserts extension dependencies which Terraform cannot handle for lifecycle.

resource "azapi_resource_action" "tf_cicdpool_setup" {
  count = local.setupcommand != null && length(local.setupblobs) >0 ? 1 : 0
  type  = "Microsoft.Compute/virtualMachineScaleSets/extensions@2023-03-01"
  resource_id = var.ostype == "Linux" ? "${azurerm_linux_virtual_machine_scale_set.tf_cicdpool_linux[0].id}/extensions/agent-bootstrap" : "${azurerm_windows_virtual_machine_scale_set.tf_cicdpool_win[0].id}/extensions/agent-bootstrap"
  method      = "PUT"
  body = jsonencode({
    properties = {
      autoUpgradeMinorVersion = true
      enableAutomaticUpgrade  = false
      publisher               = "Microsoft.Azure.Extensions"
      suppressFailures        = false
      type                    = "CustomScript"
      typeHandlerVersion      = "2.0"
      settings = {
        "fileUris" = local.setupblobs
      }
      protectedSettings = {
        "commandToExecute" = local.setupcommand
        "managedIdentity"  = { "objectId" = var.umi_client_principal_id }
      }
    }
  })
}
