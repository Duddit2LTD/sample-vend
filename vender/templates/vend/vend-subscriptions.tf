
data "local_file" "vars-files" {
  for_each = toset([for file in fileset(path.module, "vars-*.tfvars") : trimsuffix(trimprefix(file, "vars-"), ".tfvars") if endswith(file, "vars-global.tfvars") == false && endswith(file, "vars-base.tfvars") == false])
  filename = "${path.module}//vars-${each.key}.tfvars"
}

module "regions" {
  # checkov:skip=CKV_TF_1: No module hash
  for_each     = toset(split(",", var.workload_regions))
  source       = "claranet/regions/azurerm"
  version      = "6.1.0"
  azure_region = lower(each.key)
}

locals {
  geomaps = {
    "eastus"             = "us"   # East US
    "eastus2"            = "us"   # East US 2
    "southcentralus"     = "us"   # South Central US
    "westus2"            = "us"   # West US 2
    "westus3"            = "us"   # West US 3
    "southeastasia"      = "asia" # Southeast Asia
    "northeurope"        = "eu"   # North Europe
    "uksouth"            = "uk"   # UK South
    "westeurope"         = "eu"   # West Europe
    "centralus"          = "us"   # Central US
    "northcentralus"     = "us"   # North Central US
    "westus"             = "us"   # West US
    "southafricanorth"   = "saf"  # South Africa North
    "indiacentral"       = "ind"  # Central India
    "eastasia"           = "asia" # East Asia
    "japaneast"          = "ja"   # Japan East
    "koreacentral"       = "kor"  # Korea Central
    "canadacentral"      = "ca"   # Canada Central
    "francecentral"      = "fr"   # France Central
    "germanywestcentral" = "ger"  # Germany West Central
    "norwayeast"         = "nor"  # Norway East
    "switzerlandnorth"   = "swz"  # Switzerland North
    "uaenorth"           = "uae"  # UAE North
    "brazilsouth"        = "bra"  # Brazil South
    "westcentralus"      = "us"   # West Central US
    "southafricawest"    = "saf"  # South Africa West
    "australiacentral"   = "aus"  # Australia Central
    "australiacentral2"  = "aus"  # Australia Central 2
    "australiaeast"      = "aus"  # Australia East
    "australiasoutheast" = "aus"  # Australia Southeast
    "japanwest"          = "ja"   # Japan West
    "koreasouth"         = "kor"  # Korea South
    "indiasouth"         = "ind"  # South India
    "indiawest"          = "ind"  # West India
    "canadaeast"         = "can"  # Canada East
    "francesouth"        = "fr"   # France South
    "germanynorth"       = "ger"  # Germany North
    "norwaywest"         = "nor"  # Norway West
    "switzerlandwest"    = "swz"  # Switzerland West
    "ukwest"             = "uk"   # UK West
    "uaecentral"         = "uea"  # UAE Central
    "brazilsoutheast"    = "bra"  # Brazil Southeast
    "germanynortheast"   = "ger"  # "Germany Northeast"
    "germanycentral"     = "ger"  # "Germany Central"
  }


  subs         = { for i in range(length(split(",", var.workload_environments))) : "${split(",", var.workload_environments)[i]}" => { type = split(",", var.workload_subtypes)[i], region = split(",", var.workload_regions)[i], paired = lower(split(",", var.workload_pairs)[i]) == "y" } }
  substocreate = [for k, v in data.local_file.vars-files : k if length(try(regexall("subscription_id\\s*=\\s*\"\"", v.content), [])) > 0]
  subcreations = { for i in range(length(split(",", var.workload_environments))) : "${split(",", var.workload_environments)[i]}" => {
    name = lower(join("-", compact([
      var.company_prefix,
      local.subs[split(",", var.workload_environments)[i]].type,
      local.subs[split(",", var.workload_environments)[i]].paired ? local.geomaps[module.regions[local.subs[split(",", var.workload_environments)[i]].region].location_cli] : module.regions[local.subs[split(",", var.workload_environments)[i]].region].location_short,
      var.workload_name,
      split(",", var.workload_environments)[i],
    "sub"]))),
    type = local.subs[split(",", var.workload_environments)[i]].type }
  }
}


module "subscriptions" {
  for_each                         = var.no_resources ? local.subcreations : {}
  source                           = "./modules/vend-subscription"
  subscription_alias_name          = each.value.name
  subscription_display_name        = each.value.name
  subscription_workload            = each.value.type == "P" || each.value.type == "S" ? "Production" : "DevTest"
  billing_account_name             = local.core_data.billing.billing_account_name
  billing_profile_name             = local.core_data.billing.billing_profile_name
  invoice_section_name             = local.core_data.billing.invoice_section_name
  enrollment_account_name          = local.core_data.billing.enrollment_account_name
  customer_name                    = local.core_data.billing.customer_account_name
  subscription_management_group_id = lookup(local.submgs, lower(var.subscription_archetype), var.subscription_archetype)
  decomission_management_group_id  = local.core_data.decomission_management_group
}

output "subscriptions" {
  value = module.subscriptions
}
