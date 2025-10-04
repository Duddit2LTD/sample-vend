# Initial ADO Setup and project rigging

# ADO Project

data "azuredevops_project" "ado_project" {
  name  = coalesce(var.ado_target_project_name, var.ADO_PROJECT)
}

data "azuredevops_git_repository" "ado_repo" {
  project_id = data.azuredevops_project.ado_project.id
  name       = coalesce(var.ado_target_repo_name, var.ADO_REPO)
}


data "local_file" "vars-files" {
  for_each = toset([for file in fileset(path.module, "vars-*.tfvars") : trimsuffix(trimprefix(file, "vars-"), ".tfvars") if file != "vars-global.tfvars" && file != "vars-base.tfvars"])
  filename = "${path.module}//vars-${each.key}.tfvars"
}

locals {
  env_list       = concat(length(data.local_file.vars-files) > 1 ? ["global"] : [], [for i, env in data.local_file.vars-files : i])
  env_split_list = [for i, env in data.local_file.vars-files : try(regex("(?i).*create_paired.*=*.true", env.content), null) != null ? "${i}-primary,${i}-secondary" : "${i}-primary"]
  split_envs     = split(",", join(",", local.env_list))
}

# ADO Environment - utilised for platform approval gates etc.
resource "azuredevops_environment" "platform_environment" {
  for_each   = var.no_resources ? toset([]) : toset([for env in local.split_envs : env if strcontains(env, coalesce(var.workload_environment, local.workload))])
  project_id = data.azuredevops_project.ado_project.id
  name       = each.key
}

# Global Variables for this workload
module "ado_vargroup_global" {
  count          = var.global_setup ? 1 : 0
  source         = "./modules/ado-vargroup"
  ado_project_id = data.azuredevops_project.ado_project.id
  ado_url        = var.ADO_URL
  ado_pat        = local.adopat
  name           = "vend-global-${local.workload}"
  description    = "Global variables for ${local.workload}"
  variables = {
    TF_VAR_ENVIRONMENTS = {
      value = join(",", local.env_list)
    }
    TF_VAR_SPLIT_ENVIRONMENTS = {
      value = join(",", local.split_envs)
    }
    TF_VAR_BOOTSTRAPPED = {
      value  = var.BOOTSTRAP ? 0 : var.BOOTSTRAPPED == null ? 3 : var.BOOTSTRAPPED == 3 ? 3 : var.BOOTSTRAPPED + 1
    }
    // Add in any further specific global variables required for the workload, e.g. passing security objects or other items down to the workload for consumption.
  }

  secrets = {
    TF_VAR_GLOBAL_DNS_SUBSCRIPTION = {
      value  = local.core_data.dns.subscription_id
    }
    TF_VAR_GLOBAL_DNS_RESOURCE_GROUP = {
      value  = local.core_data.dns.resource_group_name
    }    
  }
}

# ADO Runner pool and service connection
module "ado_agent" {
  count      = var.cicd_setup_identity && var.no_resources == false ? 1 : 0
  source     = "./modules/ado-agentpoolandservice"
  depends_on = [module.subscription, module.subscription_resources]
  providers = {
    azurerm = azurerm.subscription
  }
  ado_project_id    = data.azuredevops_project.ado_project.id
  ado_project_name  = data.azuredevops_project.ado_project.name
  subscription_id   = module.subscription[0].subscription_id
  subscription_name = module.subscription[0].subscription_name
  workload_name     = local.workload
  environment_name  = join("-", ["primary", coalesce(var.workload_environment, local.workload)])
  resource_group    = module.subscription_resources[0].cicd_resource_group
  client_id         = module.subscription_resources[0].umi_client_id
  umi_id            = module.subscription_resources[0].umi_id
  vmss_id           = module.subscription_resources[0].vmss_id
  setup_pool        = var.cicd_agent_enabled
  min_agents        = var.cicd_agent_min_agents
  max_agents        = var.cicd_agent_max_agents
  timeout_agents    = var.cicd_agent_timeout
  recycle_agents    = var.cicd_agent_refresh_agents
}

# ADO Runner pool and service connection
module "ado_agent_pair" {
  count      = var.cicd_setup_identity && var.create_paired && var.no_resources == false ? 1 : 0
  source     = "./modules/ado-agentpoolandservice"
  depends_on = [module.paired_subscription, module.paired_subscription_resources, module.ado_agent]
  providers = {
    azurerm = azurerm.paired_subscription
  }
  ado_project_id    = data.azuredevops_project.ado_project.id
  ado_project_name  = data.azuredevops_project.ado_project.name
  subscription_id   = module.paired_subscription[0].subscription_id
  subscription_name = module.subscription[0].subscription_name
  workload_name     = local.workload
  environment_name  = join("-", ["secondary", coalesce(var.workload_environment, local.workload)])
  resource_group    = module.paired_subscription_resources[0].cicd_resource_group
  client_id         = module.paired_subscription_resources[0].umi_client_id
  umi_id            = module.paired_subscription_resources[0].umi_id
  vmss_id           = module.paired_subscription_resources[0].vmss_id
  setup_pool        = var.cicd_agent_enabled
  min_agents        = var.cicd_agent_min_agents
  max_agents        = var.cicd_agent_max_agents
  timeout_agents    = var.cicd_agent_timeout
  recycle_agents    = var.cicd_agent_refresh_agents
}


# Environment specific variables for this workload
module "ado_vargroup_environment" {
  for_each       = var.no_resources ? toset([]) : toset([for env in local.split_envs : env if strcontains(env, coalesce(var.workload_environment, local.workload))])
  source         = "./modules/ado-vargroup"
  ado_project_id = data.azuredevops_project.ado_project.id
  ado_url        = var.ADO_URL
  ado_pat        = local.adopat
  name           = "vend-${each.key}-${coalesce(var.workload_environment, local.workload)}"
  description    = "Environment (${each.key}) specific variables for ${local.workload}"
  variables = {
    environment = {
      value = coalesce(var.workload_environment, local.workload)
    }
    location = {
      value = strcontains(each.key, "-secondary") ? module.region.paired_location.location : module.region.location
    }
    region_pair = {
      value = var.create_paired
    }
    resourcegroup = {
      value = try(module.subscription_resources[0].storage_account_resource_group, "None")
    }
    pool = {
      value = try(module.ado_agent[0].pool_name, "None")
    }
    pool_secondary = {
      value = try(module.ado_agent_pair[0].pool_name, "None")
    }
    serviceConnection = {
      value = try(module.ado_agent[0].service_connection_name, "None")
    }
    secondary_ServiceConnection = {
      value = try(module.ado_agent_pair[0].service_connection_name, "None")
    }
    storageaccount = {
      value = try(module.subscription_resources[0].storage_account_name, "None")
    }
    TF_VAR_storage_account = {
      value = try(module.subscription_resources[0].storage_account_name, "None")
    }
    TF_VAR_storage_account_resource_group = {
      value = try(module.subscription_resources[0].storage_account_resource_group, "None")
    }
    TF_VAR_location = {
      value = strcontains(each.key, "-secondary") ? module.region.paired_location.location_cli : module.region.location_cli
    }
    TF_VAR_environment = {
      value = each.key
    }

    # Subscription details

    TF_VAR_subscription_id = {
      value = strcontains(each.key, "-secondary") ? module.paired_subscription[0].subscription_id : module.subscription[0].subscription_id
    }
    TF_VAR_subscription_name = {
      value = strcontains(each.key, "-secondary") ? module.paired_subscription[0].subscription_name : module.subscription[0].subscription_name
    }
    TF_VAR_subowners_group_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].owner_group_id, "None") : try(module.subscription_resources[0].owner_group_id, "None")
    }
    TF_VAR_appowners_group_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].appsupport_group_id, "None") : try(module.subscription_resources[0].appsupport_group_id, "None")
    }
    TF_VAR_secops_group_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].secops_group_id, "None") : try(module.subscription_resources[0].secops_group_id, "None")
    }
    TF_VAR_netops_group_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].netops_group_id, "None") : try(module.subscription_resources[0].netops_group_id, "None")
    }
    TF_VAR_cmk_keyvault_rg = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].keyvault_rg, "None") : try(module.subscription_resources[0].keyvault_rg, "None")
    }
    TF_VAR_cmk_keyvault_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].keyvault_name, "None") : try(module.subscription_resources[0].keyvault_name, "None")
    }
    TF_VAR_cmk_des_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].des_id, "None") : try(module.subscription_resources[0].des_id, "None")
    }
    TF_VAR_cmk_storage_key_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].storage_cmk_key_namem, "None") : try(module.subscription_resources[0].storage_cmk_key_name, "None")
    }

    # Network details
    TF_VAR_network_resource_group = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_resource_group, "None") : try(module.subscription_resources[0].network_resource_group, "None")
    }
    TF_VAR_vnet_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_vnet_name, "None") : try(module.subscription_resources[0].network_vnet_name, "None")
    }
    TF_VAR_vnet_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_vnet_id, "None") : try(module.subscription_resources[0].network_vnet_id, "None")
    }
    TF_VAR_plink_subnet_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_privatelink_subnet_name, "None") : try(module.subscription_resources[0].network_privatelink_subnet_name, "None")
    }
    TF_VAR_nsg_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_security_group_name, "None") : try(module.subscription_resources[0].network_security_group_name, "None")
    }
    TF_VAR_nsg_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_security_group_id, "None") : try(module.subscription_resources[0].network_security_group_id, "None")
    }
    TF_VAR_rt_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_route_table_name, "None") : try(module.subscription_resources[0].network_route_table_name, "None")
    }
    TF_VAR_rt_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_route_table_id, "None") : try(module.subscription_resources[0].network_route_table_id, "None")
    }
    TF_VAR_asgs = {
      value = strcontains(each.key, "-secondary") ? try(jsonencode(module.paired_subscription_resources[0].network_asgs), "None") : try(jsonencode(module.subscription_resources[0].network_asgs), "None")
    }
    TF_VAR_firewallip = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].network_firewall_ip, "None") : try(module.subscription_resources[0].network_firewall_ip, "None")
    }

    # Management Details

    TF_VAR_law_resource_group = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].log_analytics_resource_group_name, "None") : try(module.subscription_resources[0].log_analytics_resource_group_name, "None")
    }
    TF_VAR_law_resource_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].log_analytics_workspace_resource_id, "None") : try(module.subscription_resources[0].log_analytics_workspace_resource_id, "None")
    }
    TF_VAR_law_subscription_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].log_analytics_subscription_id, "None") : try(module.subscription_resources[0].log_analytics_subscription_id, "None")
    }
    TF_VAR_law_workspace_id = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].log_analytics_workspace_id, "None") : try(module.subscription_resources[0].log_analytics_workspace_id, "None")
    }
    TF_VAR_law_workspace_name = {
      value = strcontains(each.key, "-secondary") ? try(module.paired_subscription_resources[0].log_analytics_workspace_name, "None") : try(module.subscription_resources[0].log_analytics_workspace_name, "None")
    }

    // Add in any further specific global variables required for the workload, e.g. passing security objects or other items down to the workload for consumption.
  }
}

/* Approvals to be added

resource "azuredevops_check_approval" "environment_approval" {
  for_each   = azuredevops_environment.platform_environment
  project_id           = data.azuredevops_project.ado_project.id
  target_resource_id   = azuredevops_environment.environment.id
  target_resource_type = "environment"
#
  requester_can_approve = true
  approvers = [
    azuredevops_group.example.origin_id
  ]
}
*/

# Create the pipeline if being globally setup / vending the vend.

resource "azuredevops_build_definition" "vend_pipeline" {
  count      = var.global_setup ? 1 : 0
  project_id = data.azuredevops_project.ado_project.id
  name       = var.ado_target_repo_name == null ? "vend-${var.workload_name}" : "${local.workload}-${var.workload_name}"
  path       = "\\"

  ci_trigger {
    use_yaml = true
  }

  repository {
    repo_type   = "TfsGit"
    repo_id     = data.azuredevops_git_repository.ado_repo.id
    branch_name = data.azuredevops_git_repository.ado_repo.default_branch
    yml_path    = var.ado_target_repo_name == null ? "/vend-terraform.yml" : "/platform-terraform.yml"
  }
}


resource "azuredevops_pipeline_authorization" "vend_pipeline_global_variablegroup" {
  count       = var.global_setup ? 1 : 0
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_vargroup_global[0].variable_group_id
  pipeline_id = azuredevops_build_definition.vend_pipeline[0].id
  type        = "variablegroup"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}

resource "azuredevops_pipeline_authorization" "vend_pipeline_variablegroups" {
  for_each    = length(azuredevops_build_definition.vend_pipeline) > 0 ? toset([for env in local.split_envs : env if strcontains(env, coalesce(var.workload_environment, local.workload))]) : toset([])
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_vargroup_environment[each.key].variable_group_id
  pipeline_id = azuredevops_build_definition.vend_pipeline[0].id
  type        = "variablegroup"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}

# Grant pipeline access to the queue
resource "azuredevops_pipeline_authorization" "vend_pipeline_pool_primary" {
  count       = var.cicd_setup_identity && var.no_resources == false && var.cicd_agent_enabled && length(azuredevops_build_definition.vend_pipeline) > 0 ? 1 : 0
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_agent[0].queue_id
  pipeline_id = azuredevops_build_definition.vend_pipeline[0].id
  type        = "queue"
  lifecycle {
    ignore_changes = [pipeline_id, resource_id]
  }
}

# Grant pipeline access to the secondary queue
resource "azuredevops_pipeline_authorization" "vend_pipeline_pool_secondary" {
  count       = var.cicd_setup_identity && var.no_resources == false && var.cicd_agent_enabled && length(azuredevops_build_definition.vend_pipeline) > 0 && var.create_paired ? 1 : 0
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_agent_pair[0].queue_id
  pipeline_id = azuredevops_build_definition.vend_pipeline[0].id
  type        = "queue"
  lifecycle {
    ignore_changes = [pipeline_id, resource_id]
  }
}


# Grant pipeline access to the service connection
resource "azuredevops_pipeline_authorization" "vend_pipeline_serviceconnection_primary" {
  count       = var.cicd_setup_identity && var.no_resources == false && length(azuredevops_build_definition.vend_pipeline) > 0 ? 1 : 0
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_agent[0].fedaccess_id
  pipeline_id = azuredevops_build_definition.vend_pipeline[0].id
  type        = "endpoint"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}

# Grant pipeline access to the secondary service connection
resource "azuredevops_pipeline_authorization" "vend_pipeline_serviceconnection_secondary" {
  count       = var.cicd_setup_identity && var.no_resources == false && length(azuredevops_build_definition.vend_pipeline) > 0 && var.create_paired ? 1 : 0
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_agent_pair[0].fedaccess_id
  pipeline_id = azuredevops_build_definition.vend_pipeline[0].id
  type        = "endpoint"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}
