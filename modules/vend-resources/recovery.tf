module "recovery" {
  count      = var.BOOTSTRAP == false && (var.create_rsv_backup || var.create_rsv_asr) ? 1 : 0
  source     = "./modules/recovery"
  depends_on = [module.subscription, module.keyvault, module.network, module.cicdbase]
  providers = {
    azurerm = azurerm.subscription
  }
  location           = var.location
  name_prefix        = local.workload_prefix
  create_peps        = var.rsv_use_private_endpoint
  create_backup      = var.create_rsv_backup
  create_asr         = var.create_rsv_asr
  create_cmk         = var.keyvault_enabled
  subnet_id          = try(module.network[0].spoke_plink_subnet_id, null)
  dns_zones          = var.elz.dns.zones
  backup_policies_vm = var.create_rsv_backup ? var.backup_policies_vm : map({})
  tags               = local.tags
  rsv_key_uri        = try(module.keyvault[0].rsv_key_uri, null)
  rsv_key_id         = try(module.keyvault[0].rsv_key_id, null)
  storage_key_name   = try(module.keyvault[0].storage_key_name, null)
  keyvault_id        = try(module.keyvault[0].keyvault_id, null)
  keyvault_uri       = try(module.keyvault[0].keyvault_uri, null)
}
