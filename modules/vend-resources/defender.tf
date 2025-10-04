# module "security_center" {
#   count = var.BOOTSTRAP == false && var.paired_is_same_id == false ? 1 : 0
#   source     = "./modules/securitycenter"
#   depends_on = [module.subscription, module.diagstorage]
#   providers = {
#     azurerm = azurerm.subscription
#     azapi   = azapi
#   }
#   location                       = var.location
#   resource_group_name            = azurerm_resource_group.core.name
#   sccontact                      = var.elz.securitycenter.sccontact
#   scemail                        = var.elz.securitycenter.scemail
#   sctelephone                    = var.elz.securitycenter.sctelephone
#   enableappsecurity              = true
#   enabledefenderatp              = true
#   enablesentinel                 = false
#   autoprovision                  = true
#   log_analytics_resource_id      = local.log_analytics_workspace_resource_id
#   log_analytics_workspace_id     = local.log_analytics_workspace_resource_id
#   log_analytics_workspace_region = local.log_analytics_workspace_region
# }
