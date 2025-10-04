# Initial ADO Setup and project creation/validation

module "ado_project" {
 source = "./modules/ado-project"
 ado_project = var.ADO_PROJECT
}

module "ado_repovars" {
  source = "./modules/ado-repovars"
  ado_project_id = module.ado_project.project_id
  repo_name = coalesce(var.ADO_REPO,"platform-${var.workload_name}")
  build_queue_name = null
  variables = {
    environments = {
      value = var.environments
    }
    dns_susbcription_id = {
      value = local.core_data.dns.subscription_id
      secret = true
    }
    dns_resource_group_name = {
      value = local.core_data.dns.resource_group_name
      secret = true
    }

    // Add in any specific global variables required for the workload, e.g. passing security objects or other items down to the workload for consumption.

  }
}




