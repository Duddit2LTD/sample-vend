module "rubrik" {
    count                 = var.no_resources ? 0 : 1
    source                = "tfregistry.freshfieldsbruckhaus.com/freshfields/rubrik_vend/azurerm"
    providers = {
        azurerm           = azurerm.subscription
    }
    version               = "0.0.5"
    depends_on            = [module.subscription]
    subscription_id       = coalesce(
                            try(
                                module.subscription[0].subscription_id, ""),
                                local.core_data.dns.subscription_id
                           )
    rubrik_features       = data.terraform_remote_state.cicd.outputs.rubrik-data.polaris_features
    rubrik_service        = data.terraform_remote_state.cicd.outputs.rubrik-data.polaris_service
    rubrik_sub_roles      = data.terraform_remote_state.cicd.outputs.rubrik-data.polaris_sub_roles
    rubrik_rg_roles       = data.terraform_remote_state.cicd.outputs.rubrik-data.polaris_rg_roles
    rubrik_azure_scope    = module.subscription[0].subscription_resource_id
    company_prefix        = "fbd"
    short_code            = lookup(local.subshortcodes, var.subscription_type, "p")
    location              = module.region.location
    tags                  = var.tags
    dual_region_validation = try(
                            module.subscription[0].subscription_id == module.paired_subscription[0].subscription_id,
                            false
                           )
}