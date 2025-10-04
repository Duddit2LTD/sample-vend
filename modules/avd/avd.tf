
data "azurerm_subnet" "subnet" {
  virtual_network_name = var.vnet
  resource_group_name  = var.vnet_rg
  name                 = var.subnet
}

data "azurerm_application_security_group" "asgs" {
  for_each            = toset(var.asgs)
  name                = each.key
  resource_group_name = var.vnet_rg
}

resource "azurerm_resource_group" "jumpbox" {
  name     = module.naming.resource_group.name
  location = module.region.location
  tags     = var.tags
}

// Random secret for local admin (rubbish, but no other way in TF)

resource "random_password" "avdpwd" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "azurerm_key_vault_secret" "avd-secret" {
  name            = module.naming.virtual_machine.name
  value           = random_password.avdpwd.result
  key_vault_id    = var.key_vault
  content_type    = "text/plain"
  expiration_date = timeadd(timestamp(), "900h")
}

resource "azurerm_network_interface" "jumpbox_nic" {
  for_each            = toset(var.avdhosts)
  name                = "fbd-${each.key}-nic"
  location            = azurerm_resource_group.jumpbox.location
  resource_group_name = azurerm_resource_group.jumpbox.name

  ip_configuration {
    name                          = "fbd-${each.key}-ipconfig"
    subnet_id                     = data.azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

locals {
  workloadhash = substr(sha256("${var.workload_name}${var.workload_environment}"),0,6)

  # Nested loop over both lists, and flatten the result.
  asgtonic = distinct(flatten([
    for avd in toset(var.avdhosts) : [
      for asg in toset(var.asgs) : {
        nic = avd
        asg = asg
      }
    ]
  ]))
}

resource "azurerm_network_interface_application_security_group_association" "jumpbox_asg" {
  for_each = { for asglink in local.asgtonic: "${asglink.nic}.${asglink.asg}" => asglink }
  network_interface_id          = azurerm_network_interface.jumpbox_nic[each.value.nic].id
  application_security_group_id = data.azurerm_application_security_group.asgs[each.value.asg].id 
}

resource "azurerm_windows_virtual_machine" "jumpbox" {
  # checkov:skip=CKV_AZURE_50: We need extensions to setup an AVD pool
  for_each                   = toset(var.avdhosts)
  name                       = "${replace(var.name_prefix,"-","")}${local.workloadhash}${module.region.location_short}${each.key}-vm"
  resource_group_name        = azurerm_resource_group.jumpbox.name
  location                   = azurerm_resource_group.jumpbox.location
  size                       = "Standard_B4ms"
  admin_password             = random_password.avdpwd.result
  admin_username             = var.username
  computer_name              = "${replace(var.name_prefix,"-","")}${local.workloadhash}${module.region.location_short}${each.key}"
  provision_vm_agent         = true
  secure_boot_enabled        = false
  encryption_at_host_enabled = true
  timezone                   = "UTC"

  boot_diagnostics {
    storage_account_uri = null
  }

  source_image_id = var.image.id

  dynamic "source_image_reference" {
    for_each = var.image.id == null ? range(1) : range(0)
    content {
      publisher = var.image.publisher
      offer     = var.image.offer
      sku       = var.image.sku
      version   = var.image.version
    }
  }

  os_disk {
    storage_account_type   = "StandardSSD_LRS"
    caching                = "ReadWrite"
    disk_encryption_set_id = var.des
  }

  identity {
    type = "SystemAssigned"
  }

  network_interface_ids = [
    azurerm_network_interface.jumpbox_nic[each.key].id
  ]
}

resource "azurerm_virtual_machine_extension" "jumpbox_monitor" {
  for_each                   = toset(var.avdhosts)
  name                       = "azuremonitoragentext"
  virtual_machine_id         = azurerm_windows_virtual_machine.jumpbox[each.key].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
}

// If using AAD join
resource "azurerm_virtual_machine_extension" "jumpbox_aad" {
  depends_on                 = [azurerm_virtual_machine_extension.jumpbox_monitor]
  for_each                   = var.adjoinuser == null && var.adjoinpwd == null ? toset(var.avdhosts) : toset([])
  name                       = "aadjoinext"
  virtual_machine_id         = azurerm_windows_virtual_machine.jumpbox[each.key].id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = "AADLoginForWindows"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = false
  settings                   = null
  /*settings                     = <<SETTINGS
    {
    "mdmId": "0000000a-0000-0000-c000-000000000000"
    }
    SETTINGS  */
}

// If using true domain joined setup
resource "azurerm_virtual_machine_extension" "jumpbox_ad" {
  depends_on           = [azurerm_virtual_machine_extension.jumpbox_monitor]
  for_each             = var.adjoinuser != null && var.adjoinpwd != null ? toset(var.avdhosts) : toset([])
  name                 = "adjoinext"
  virtual_machine_id   = azurerm_windows_virtual_machine.jumpbox[each.key].id
  publisher            = "Microsoft.Compute"
  type                 = "JsonADDomainExtension"
  type_handler_version = "1.3"
  # What the settings mean: https://docs.microsoft.com/en-us/windows/desktop/api/lmjoin/nf-lmjoin-netjoindomain
  settings = jsonencode(
    {
      Name    = "${var.domainname}"
      OUPath  = "${var.oupath}"
      User    = "${var.adjoinuser}"
      Restart = "true"
      Options = "3"
    }
  )
  protected_settings = jsonencode(
    {
      Password = "${var.adjoinpwd}"
    }
  )
  lifecycle {
    ignore_changes = [tags]
  }
}

resource "azurerm_virtual_desktop_host_pool" "jumpbox_avd" {
  location            = azurerm_resource_group.jumpbox.location
  resource_group_name = azurerm_resource_group.jumpbox.name

  name                             = "${local.workload_prefix}-pool"
  friendly_name                    = local.workload_prefix
  validate_environment             = true
  start_vm_on_connect              = true
  custom_rdp_properties            = "audiocapturemode:i:0;audiomode:i:2;enablecredsspsupport:i:1;autoreconnection enabled:i:1;bandwidthautodetect:i:1;networkautodetect:i:1;compression:i:1;videoplaybackmode:i:1;encode redirected video capture:i:0;redirected video capture encoding quality:i:0;camerastoredirect:s:;devicestoredirect:s:;drivestoredirect:s:;redirectclipboard:i:${var.enable_clipboard ? 1 : 0};redirectcomports:i:0;redirectlocation:i:0;redirectprinters:i:0;redirectsmartcards:i:0;redirectwebauthn:i:0;usbdevicestoredirect:s:;keyboardhook:i:1;enablerdsaadauth:i:1;use multimon:i:1"
  description                      = "Adatis Session Pool"
  type                             = "Personal"
  personal_desktop_assignment_type = "Automatic"
  maximum_sessions_allowed         = 999999
  load_balancer_type               = "Persistent"
  scheduled_agent_updates {
    enabled = true
    schedule {
      day_of_week = "Saturday"
      hour_of_day = 2
    }
  }
  lifecycle {
    ignore_changes = [tags]
  }
}

resource "azurerm_virtual_desktop_host_pool_registration_info" "registrationinfo" {
  hostpool_id     = azurerm_virtual_desktop_host_pool.jumpbox_avd.id
  expiration_date = timeadd(timestamp(), "30h")
}

resource "azurerm_virtual_machine_extension" "vmext_script" {
  for_each                   = var.script != null ? toset(var.avdhosts) : toset([])
  name                       = "avd_script"
  virtual_machine_id         = azurerm_windows_virtual_machine.jumpbox[each.key].id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true
  settings                   = jsonencode({})
  protected_settings         = jsonencode({ commandToExecute = "${var.script}" })
  depends_on = [
    azurerm_virtual_machine_extension.jumpbox_aad,
    azurerm_virtual_desktop_host_pool.jumpbox_avd
  ]
}

resource "azurerm_virtual_machine_extension" "vmext_dsc" {

  for_each                   = toset(var.avdhosts)
  name                       = "avd_dsc"
  virtual_machine_id         = azurerm_windows_virtual_machine.jumpbox[each.key].id
  publisher                  = "Microsoft.Powershell"
  type                       = "DSC"
  type_handler_version       = "2.73"
  auto_upgrade_minor_version = true

  settings = <<-SETTINGS
    {
      "modulesUrl": "https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_09-08-2022.zip",
      "configurationFunction": "Configuration.ps1\\AddSessionHost",
      "properties": {
        "HostPoolName":"${azurerm_virtual_desktop_host_pool.jumpbox_avd.name}"
      }
    }
SETTINGS

  protected_settings = <<PROTECTED_SETTINGS
  {
    "properties": {
      "registrationInfoToken": "${azurerm_virtual_desktop_host_pool_registration_info.registrationinfo.token}"
    }
  }
PROTECTED_SETTINGS

  depends_on = [
    azurerm_virtual_machine_extension.jumpbox_aad,
    azurerm_virtual_desktop_host_pool.jumpbox_avd,
    azurerm_virtual_machine_extension.vmext_script
  ]
}

resource "azurerm_virtual_desktop_application_group" "avd_appgroup" {
  name                = "${local.workload_prefix}-vdi"
  description         = "${var.workload_name} AVD Group (${var.workload_environment})"
  location            = azurerm_resource_group.jumpbox.location
  resource_group_name = azurerm_resource_group.jumpbox.name
  type                = "Desktop"
  host_pool_id        = azurerm_virtual_desktop_host_pool.jumpbox_avd.id
}

resource "azurerm_virtual_desktop_workspace" "avd_workspace" {
  name                = "${local.workload_prefix}-wks"
  location            = azurerm_resource_group.jumpbox.location
  resource_group_name = azurerm_resource_group.jumpbox.name
}

resource "azurerm_virtual_desktop_workspace_application_group_association" "avd_workspace_pool_association" {
  workspace_id         = azurerm_virtual_desktop_workspace.avd_workspace.id
  application_group_id = azurerm_virtual_desktop_application_group.avd_appgroup.id
}

data "azurerm_role_definition" "desktop_user_role" {
  name = "Virtual Machine Administrator Login"
}

resource "azurerm_role_assignment" "role" {
  count              = var.set_security_group ? 1 : 0
  scope              = azurerm_resource_group.jumpbox.id
  role_definition_id = data.azurerm_role_definition.desktop_user_role.id
  principal_id       = var.security_group
}

resource "azurerm_role_assignment" "desktop-virtualisation-user" {
  count                = var.set_security_group ? 1 : 0
  scope                = azurerm_virtual_desktop_application_group.avd_appgroup.id
  role_definition_name = "Desktop Virtualization User"
  principal_id         = var.security_group
}
