# Initial ADO Setup and project rigging

# ADO Project

locals {
  workload_sanity = trimprefix(trimsuffix(replace(replace(var.workload_name, "/[^A-Za-z0-9]/", "-"), "/-{2,}/", "-"), "-"), "-")
}

data "azuredevops_project" "ado_project" {
  name = coalesce(var.ado_target_project_name, var.ADO_PROJECT)
}

data "azuredevops_git_repository" "ado_repo" {
  project_id = data.azuredevops_project.ado_project.id
  name       = coalesce(var.ado_target_repo_name, var.ADO_REPO)
}

locals {
  env_name       = coalesce(var.workload_environment, local.workload)
  pipelinename   = var.ado_target_repo_name == null ? "vend-${var.workload_name}" : "platform-${var.workload_name}"
  split_envs     = split(",", var.workload_environments)
  envslist       = join("\r\n", [for i in range(length(local.split_envs)) : "  - name: '${local.split_envs[i]}'\r\n    sequenceFwd: ${i > 0 ? local.split_envs[tonumber(i) - 1] : "None"}\r\n    sequenceBck: ${i < length(local.split_envs) - 1 ? local.split_envs[tonumber(i) + 1] : "None"}\r\n"])
  split_envs_filtered = [for env in local.split_envs : env if env == local.env_name || env == "${local.env_name}-primary" || env == "${local.env_name}-secondary"]
  envswithpipeline = {
    for env in local.split_envs_filtered : env => one([for x in jsondecode(data.http.pipelines.response_body).value : tostring(x.id) if x.name == local.pipelinename])
  }
}

# ADO Admins

data "azuredevops_group" "project_admins" {
  project_id = data.azuredevops_project.ado_project.id
  name       = "Project Administrators"
}

resource "azuredevops_group_membership" "project_admins" {
  count   = var.global_setup && var.BOOTSTRAP == false ? 1 : 0
  group   = data.azuredevops_group.project_admins.descriptor
  members = var.ado_target_project_admins
  mode    = "add"
}

# ADO Teams
resource "azuredevops_group" "ado_groups" {
  for_each  = var.global_setup && var.BOOTSTRAP == false ? var.ado_target_project_teams : {}
  origin_id = azuread_group.tf_group_adogroups[each.key].id
}

#resource "azuredevops_group_entitlement" "ado_groups" {
#  for_each             = var.global_setup && var.BOOTSTRAP == false ? var.ado_target_project_teams : {}
#  origin_id            = azuread_group.tf_group_adogroups[each.key].id
#  origin               = "aad"
#  account_license_type = var.ado_target_project_teams[each.key].account_license_type
#  licensing_source     = var.ado_target_project_teams[each.key].licensing_source
#}

resource "azuredevops_team" "ado_teams" {
  for_each    = var.global_setup && var.BOOTSTRAP == false ? var.ado_target_project_teams : {}
  project_id  = data.azuredevops_project.ado_project.id
  name        = each.key
  description = each.value.description
}

resource "azuredevops_team_members" "ado_team_group_member" {
  for_each   = var.global_setup && var.BOOTSTRAP == false ? var.ado_target_project_teams : {}
  project_id = data.azuredevops_project.ado_project.id
  team_id    = azuredevops_team.ado_teams[each.key].id
  mode       = "add"
  members = [
    azuredevops_group.ado_groups[each.key].descriptor
  ]
}

# ADO Template Repo Files

data "azuredevops_group" "projectcollectionadmins" {
  project_id = data.azuredevops_project.ado_project.id
  name       = "Project Administrators"
}

resource "azuredevops_git_permissions" "git-permissions" {
  count         = var.no_resources ? 1 : 0
  project_id    = data.azuredevops_project.ado_project.id
  principal     = data.azuredevops_group.projectcollectionadmins.id
  repository_id = data.azuredevops_git_repository.ado_repo.id
  permissions = {
    CreateRepository        = "Allow"
    DeleteRepository        = "Allow"
    RenameRepository        = "Allow"
    CreateBranch            = "Allow"
    CreateTag               = "Allow"
    GenericContribute       = "Allow"
    EditPolicies            = "Allow"
    PullRequestContribute   = "Allow"
    PolicyExempt            = "Allow"
    PullRequestBypassPolicy = "Allow"
    PolicyExempt            = "Allow"
    ForcePush               = "Allow"
  }
}

data "template_file" "pipeline" {
  count    = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? 1 : 0
  template = file("${path.module}/template/platform-terraform.yml.tpl")
  vars = {
    workload     = local.workload
    environments = local.envslist
  }
}

resource "azuredevops_git_repository_file" "vend-pipeline" {
  depends_on          = [azuredevops_git_permissions.git-permissions]
  count               = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? 1 : 0
  repository_id       = data.azuredevops_git_repository.ado_repo.id
  file                = "platform-terraform.yml"
  content             = data.template_file.pipeline[0].rendered
  branch              = data.azuredevops_git_repository.ado_repo.default_branch
  commit_message      = "Initial setup of landing zone for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_branch" "initial_branch" {
  count         = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? 1 : 0
  depends_on    = [azuredevops_git_repository_file.vend-pipeline]
  repository_id = data.azuredevops_git_repository.ado_repo.id
  name          = "feature-${local.workload_sanity}"
  ref_branch    = data.azuredevops_git_repository.ado_repo.default_branch
}

data "template_file" "devscript" {
  count    = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? 1 : 0
  template = file("${path.module}/template/developers/rigfordev.ps1.tpl")
  vars = {
    adourl       = var.ADO_URL
    project      = coalesce(var.ado_target_project_name, var.ADO_PROJECT)
    workload     = local.workload
  }
}

resource "azuredevops_git_repository_file" "dev-script" {
  count               = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? 1 : 0
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  repository_id       = data.azuredevops_git_repository.ado_repo.id
  file                = "/developers/rigfordev.ps1"
  content             = data.template_file.devscript[0].rendered
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch[0].name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_file" "global-vars" {
  count               = var.no_resources ? 1 : 0
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  repository_id       = data.azuredevops_git_repository.ado_repo.id
  file                = "vars-global.tfvars"
  content             = "# Use this file for variables across all environments"
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch[0].name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = true
}

resource "azuredevops_git_repository_file" "vend-vars" {
  count               = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? length(toset(local.split_envs)) : 0
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  repository_id       = data.azuredevops_git_repository.ado_repo.id
  file                = "vars-${local.split_envs[count.index]}.tfvars"
  content             = "# Use this file for variables specific to this environment"
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch[0].name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = true
}

resource "azuredevops_git_repository_file" "vend-files" {
  for_each            = var.no_resources && coalesce(var.ado_target_project_name, var.ADO_PROJECT) != var.ADO_PROJECT ? toset([for x in fileset(path.module, "/template/**") : x if strcontains(x, ".tpl") == false]) : toset([])
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  repository_id       = data.azuredevops_git_repository.ado_repo.id
  file                = replace(each.value, "template/", "")
  content             = file(each.value)
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch[0].name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = strcontains(each.value, "README.md") ? true : false
}


# ADO Environment - utilised for platform approval gates etc.
resource "azuredevops_environment" "platform_environment" {
  for_each   = var.no_resources ? toset([]) : toset([for env in local.split_envs : env if env == coalesce(var.workload_environment, local.workload)])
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
    workload = {
      value = local.workload
    }
    TF_VAR_ENVIRONMENTS = {
      value = join(",", local.split_envs)
    }
    TF_VAR_SPLIT_ENVIRONMENTS = {
      value = join(",", local.split_envs)
    }    
    TF_VAR_GLOBAL_DNS_SUBSCRIPTION = {
      value  = local.core_data.dns.subscription_id
    }
    TF_VAR_GLOBAL_DNS_RESOURCE_GROUP = {
      value  = local.core_data.dns.resource_group_name
    }
    TF_VAR_BOOTSTRAPPED = {
      value  = var.BOOTSTRAP ? 0 : var.BOOTSTRAPPED == null ? 3 : var.BOOTSTRAPPED == 3 ? 3 : var.BOOTSTRAPPED + 1
    }
    // Add in any further specific global variables required for the workload, e.g. passing security objects or other items down to the workload for consumption.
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
  for_each       = var.no_resources ? toset([]) : toset([for env in local.split_envs : env if env == coalesce(var.workload_environment, local.workload)])
  source         = "./modules/ado-vargroup"
  ado_project_id = data.azuredevops_project.ado_project.id
  ado_url        = var.ADO_URL
  ado_pat        = local.adopat
  name           = "vend-${local.workload}-${coalesce(var.workload_environment, local.workload)}"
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
  name       = var.ado_target_repo_name == null ? "vend-${var.workload_name}" : "${local.workload}-${var.ado_target_repo_name}"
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

resource "azuredevops_branch_policy_build_validation" "validate_policy" {
  count      = var.global_setup ? 1 : 0
  project_id = data.azuredevops_project.ado_project.id

  enabled  = true
  blocking = true

  settings {
    display_name        = "${var.workload_name} Validation Policy"
    build_definition_id = azuredevops_build_definition.vend_pipeline[0].id
    valid_duration      = 720
    filename_patterns = [
      "*.tf"
    ]

    scope {
      repository_id  = data.azuredevops_git_repository.ado_repo.id
      match_type     = "Prefix"
      repository_ref = "refs/heads/"
    }
  }
}

data "http" "pipelines" {
  depends_on = [azuredevops_build_definition.vend_pipeline]
  url        = "${local.adoprojecturl}/_apis/build/definitions?api-version=7.1-preview.7"
  request_headers = {
    Accept        = "application/json"
    Authorization = "Bearer ${local.adopat}"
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
  depends_on  = [data.http.pipelines]
  for_each    = var.no_resources == false ? local.envswithpipeline : {}
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = module.ado_vargroup_environment[each.key].variable_group_id
  pipeline_id = each.value
  type        = "variablegroup"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}

# Grant pipeline access to the queues
resource "azuredevops_pipeline_authorization" "vend_pipeline_pool" {
  depends_on  = [data.http.pipelines]
  for_each    = var.cicd_setup_identity && var.no_resources == false && var.cicd_agent_enabled ? local.envswithpipeline : {}
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = strcontains(each.key, "-secondary") ? module.ado_agent_pair[0].queue_id : module.ado_agent[0].queue_id
  pipeline_id = each.value
  type        = "queue"
  lifecycle {
    ignore_changes = [pipeline_id, resource_id]
  }
}

# Grant pipeline access to the service connection
resource "azuredevops_pipeline_authorization" "vend_pipeline_serviceconnection" {
  depends_on  = [data.http.pipelines]
  for_each    = var.cicd_setup_identity && var.no_resources == false ? local.envswithpipeline : {}
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = strcontains(each.key, "-secondary") ? module.ado_agent_pair[0].fedaccess_id : module.ado_agent[0].fedaccess_id
  pipeline_id = each.value
  type        = "endpoint"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}

# Grant pipeline access to each environment created
resource "azuredevops_pipeline_authorization" "vend_pipeline_environment" {
  depends_on  = [data.http.pipelines]
  for_each    = var.no_resources == false ? local.envswithpipeline : {}
  project_id  = data.azuredevops_project.ado_project.id
  resource_id = azuredevops_environment.platform_environment[each.key].id
  pipeline_id = each.value
  type        = "environment"
  lifecycle {
    ignore_changes = [pipeline_id]
  }
}

# Ensure the validate pool is present to allow init / validate with the terraform registry.

data "azuredevops_agent_pool" "validatepool" {
  name = "CICD Terraform Validation Pool"
}

resource "azuredevops_agent_queue" "validatepool" {
  depends_on  = [data.http.pipelines]
  project_id    = data.azuredevops_project.ado_project.id
  agent_pool_id = data.azuredevops_agent_pool.validatepool.id
  lifecycle {
    ignore_changes = [agent_pool_id]
  }
}



