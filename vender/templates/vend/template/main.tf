module "naming_workload" {
  # checkov:skip=CKV_TF_1: Module has no hash
  source = "Azure/naming/azurerm"
  prefix = compact([var.company_prefix, var.environment_prefix, var.product])
}

resource "azurerm_resource_group" "workload" {
  name     = module.naming_workload.resource_group.name
  location = module.region.location
  tags = merge(
    var.default_tags,
    {
      applicationowner       = "TBC"
      applicationname        = "${var.product}"
      applicationsupportteam = "TBC"
      backup                 = "Rubrik"
      change-request-ref     = "TBC"
      costcentre             = "IT"
      iac-or-portal          = "iac"
      creationdate           = "TBC"
      createdby              = "TBC"
      disasterrecovery       = "TBC"
      environment            = "${var.environment_prefix}"
      matternumber           = "N/A"
      notes                  = "Components for ${var.product}"         
  })
}
