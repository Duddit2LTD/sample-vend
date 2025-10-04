locals {
  iscidr =  try(length(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}($|/([1-9]|[12][0-9]|3[012]))$",var.address_space))>0,false)
}

module "ipam" {
  source                = "tfregistry.freshfieldsbruckhaus.com/freshfields/azurerm-ipam-vend/azurerm"
  version               = "1.0.1"
  address_space         = var.address_space
  network_name          = var.network_name
  regional_site_code    = var.regional_site_code
  regional_country_code = var.regional_country_code
  regional_cidr         = var.production ? var.regional_prod_cidr : var.regional_nonprod_cidr
}