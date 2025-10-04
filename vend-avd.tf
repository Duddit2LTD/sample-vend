variable "avd_count" {
    type = number
    default = 0
}

resource "azapi_resource_action" "avd" {
  count  = var.no_resources == false && var.virtual_network_enabled && var.avd_count > 0 ? 1 : 0
  depends_on = [module.subscription_resources]
  type        = "Microsoft.Resources/providers@2021-04-01"
  resource_id = "/subscriptions/${module.subscription[0].subscription_id}/providers/Microsoft.DesktopVirtualization"
  action      = "register"
  method      = "POST"
}

data "azurerm_key_vault_secret" "joinusr" {
  count  = var.no_resources == false && var.virtual_network_enabled && var.avd_count > 0 ? 1 : 0
  name         = "avd-join-uid"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

data "azurerm_key_vault_secret" "joinpwd" {
  count  = var.no_resources == false && var.virtual_network_enabled && var.avd_count > 0 ? 1 : 0
  name         = "avd-join-pass"
  key_vault_id = "/subscriptions/3deaf0ca-5049-4244-9c36-d0ed6ce50924/resourceGroups/fbd-p-eun-cicd-core-rg/providers/Microsoft.KeyVault/vaults/eun-cicd-kv-ntpe"
}

module "jumpbox" {
  source = "./modules/avd"
  count  = var.no_resources == false && var.virtual_network_enabled && var.avd_count > 0 ? 1 : 0
  depends_on = [module.subscription_resources, azapi_resource_action.avd]
  providers = {
    azurerm = azurerm.subscription
  }
  location = var.location
  name_prefix = "${var.company_prefix}-${lookup(local.subshortcodes, var.subscription_type, "p")}"
  workload_name = var.workload_name
  workload_environment = var.workload_environment
  vnet = module.subscription_resources[0].network_vnet_name
  vnet_rg = module.subscription_resources[0].network_resource_group
  subnet = "sn-privatelink"
  asgs = ["asg-cicdagents","asg-domainmember"]
  key_vault = module.subscription_resources[0].keyvault_id
  des = module.subscription_resources[0].des_id
  tags = var.tags
  username = "fbdadmin"
  avdhosts = [for x in range(var.avd_count) :  format("%02s", tonumber(x))]
  set_security_group = var.role_assignment_enabled 
  security_group = var.role_assignment_enabled ? module.subscription_resources[0].appsupport_group_id : null
  enable_clipboard = false
  adjoinuser = data.azurerm_key_vault_secret.joinusr[0].value
  adjoinpwd = data.azurerm_key_vault_secret.joinpwd[0].value
  domainname = "freshfieldsbruckhaus.com"
  oupath = "OU=Dev,OU=Personal,OU=Session Host,OU=FBD,OU=AVD,DC=freshfieldsbruckhaus,DC=com"
  #script = "powershell -ExecutionPolicy Unrestricted -Command \"iex ((New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1')) ; choco feature enable -n=allowGlobalConfirmation ; choco install visualstudiocode -y ; choco install git -y ; choco install terraform --version=1.5.7 ; choco install azure-cli ; choco feature disable -n=allowGlobalConfirmation ; exit 0;\""
}
