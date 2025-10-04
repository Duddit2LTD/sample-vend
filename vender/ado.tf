data "azuredevops_client_config" "ado_client" {}

data "azuredevops_project" "project" {
  name = var.ADO_PROJECT
}

locals {
  workload_sanity = trimprefix(trimsuffix(replace(replace(var.WORKLOAD, "/[^A-Za-z0-9]/", "-"), "/-{2,}/", "-"), "-"), "-")
}

// Construct the requested repo, and install the relevant code and rig a pipeline against it.
resource "azuredevops_git_repository" "tf_repo" {
  # checkov:skip=CKV2_ADO_1: Policies are defined at project level
  project_id     = data.azuredevops_project.project.id
  name           = "vend-${local.workload_sanity}"
  default_branch = "refs/heads/main"
  initialization {
    init_type = "Clean"
  }
  lifecycle {
    ignore_changes = [
      initialization
    ]
  }
}

data "azuredevops_projects" "ado_projects" {
  name = var.TARGET_PROJECT
}

module "ado_project" {
  depends_on              = [data.azuredevops_projects.ado_projects]
  count                   = length(data.azuredevops_projects.ado_projects.projects) > 0 ? 0 : 1
  source                  = "./../modules/ado-project"
  ado_project_name        = var.TARGET_PROJECT
  ado_project_description = var.TARGET_PROJECT
}

data "azuredevops_project" "TARGET_PROJECT" {
  depends_on = [data.azuredevops_projects.ado_projects, module.ado_project]
  name       = var.TARGET_PROJECT
}

module "ado_repo" {
  source         = "./../modules/ado-repo"
  ado_project_id = data.azuredevops_project.TARGET_PROJECT.id
  repo_name      = var.TARGET_REPO
}

data "azapi_resource_id" "blobservice" {
  type      = "Microsoft.Storage/storageAccounts/blobServices@2021-06-22"
  name      = "default"
  parent_id = "/subscriptions/${var.SUBSCRIPTION_ID}/resourceGroups/${var.STORAGE_ACCOUNT_RESOURCE_GROUP}/providers/Microsoft.Storage/storageAccounts/${var.STORAGE_ACCOUNT}"
}


resource "azapi_resource" "state_container" {
  type      = "Microsoft.Storage/storageAccounts/blobServices/containers@2022-09-01"
  name      = lower(local.workload_sanity)
  parent_id = data.azapi_resource_id.blobservice.resource_id
  body = jsonencode({
    properties = {
      immutableStorageWithVersioning = {
        enabled = false
      }
      metadata     = {}
      publicAccess = "None"
    }
  })
  lifecycle {
    ignore_changes = [parent_id]
  }
}

data "azuredevops_group" "projectcollectionadmins" {
  project_id = data.azuredevops_project.project.id
  name       = "Project Administrators"
}

resource "azuredevops_git_permissions" "git-permissions" {
  project_id    = data.azuredevops_project.project.id
  principal     = data.azuredevops_group.projectcollectionadmins.id
  repository_id = azuredevops_git_repository.tf_repo.id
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
  }
}

locals {
  environments = split(",", var.ENVIRONMENTLIST)
  envswithbase = split(",", "base,${var.ENVIRONMENTLIST}")
  envslist     = join("\r\n", [for i in range(length(local.envswithbase)) : "  - name: '${local.envswithbase[i]}'\r\n    sequenceFwd: ${i > 0 ? local.envswithbase[tonumber(i) - 1] : "None"}\r\n    sequenceBck: ${i < length(local.envswithbase) - 1 ? local.envswithbase[tonumber(i) + 1] : "None"}\r\n"])
}


data "template_file" "pipeline" {
  template = file("${path.module}/templates/vend/vend-terraform.yml.tpl")
  vars = {
    project      = var.ADO_PROJECT
    workload     = local.workload_sanity
    environments = local.envslist
  }
}

resource "azuredevops_git_repository_file" "vend-pipeline" {
  depends_on          = [azuredevops_git_permissions.git-permissions]
  repository_id       = azuredevops_git_repository.tf_repo.id
  file                = "pipelines/vend-terraform.yml"
  content             = data.template_file.pipeline.rendered
  branch              = azuredevops_git_repository.tf_repo.default_branch
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_branch" "initial_branch" {
  depends_on    = [azuredevops_git_repository_file.vend-pipeline]
  repository_id = azuredevops_git_repository.tf_repo.id
  name          = "feature-vend-${local.workload_sanity}"
  ref_branch    = azuredevops_git_repository.tf_repo.default_branch
}

data "template_file" "variables-elz" {
  template = file("${path.module}/templates/vend/data-elz.tf.tpl")
  vars = {
    cicd_storage_account = var.STORAGE_ACCOUNT
    cicd_container       = var.STORAGE_CONTAINER
    cicd_state           = var.STORAGE_STATE_FILE
  }
}

data "template_file" "variables-base" {
  template = file("${path.module}/templates/vend/data-base.tf.tpl")
  vars = {
    cicd_storage_account = var.STORAGE_ACCOUNT
  }
}

data "template_file" "variables-global" {
  template = file("${path.module}/templates/vend/vars-global.tfvars.tpl")
  vars = {
    workload     = local.workload_sanity
    environments = var.ENVIRONMENTLIST
    regions      = var.REGIONS
    subtypes     = var.SUBTYPES
    paired       = var.PAIRS
    project      = var.TARGET_PROJECT
    description  = var.TARGET_PROJECT
    repo         = var.TARGET_REPO
  }
}

data "template_file" "variables-vends" {
  #  for_each = toset(local.environments)
  count    = length(toset(local.environments))
  template = file("${path.module}/templates/vend/vars-vend.tfvars.tpl")
  vars = {
    location    = split(",", var.REGIONS)[count.index]
    archetype   = var.ARCHETYPE
    subtype     = split(",", var.SUBTYPES)[count.index] == "P" ? "Production" : split(",", var.SUBTYPES)[count.index] == "S" ? "Staging" : split(",", var.SUBTYPES)[count.index] == "T" ? "Testing" : split(",", var.SUBTYPES)[count.index] == "D" ? "Development" : split(",", var.SUBTYPES)[count.index] == "SBX" ? "Sandbox" : "Production"
    subnet      = split(",", var.SUBNETS)[count.index]
    paired      = split(",", var.PAIRS)[count.index] == "Y" ? "true" : "false"
    workload    = local.workload_sanity
    environment = local.environments[count.index]
    date        = formatdate("DD/MM/YYYY",timestamp())
  }
}

resource "azuredevops_git_repository_file" "elz-data" {
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  repository_id       = azuredevops_git_repository.tf_repo.id
  file                = "data-elz.tf"
  content             = data.template_file.variables-elz.rendered
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch.name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_file" "base-data" {
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  repository_id       = azuredevops_git_repository.tf_repo.id
  file                = "data-base.tf"
  content             = data.template_file.variables-base.rendered
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch.name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_file" "vend-global-vars" {
  depends_on = [azuredevops_git_repository_branch.initial_branch]
  #for_each            = toset(local.environments)
  repository_id       = azuredevops_git_repository.tf_repo.id
  file                = "vars-global.tfvars"
  content             = data.template_file.variables-global.rendered
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch.name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_file" "vend-vars" {
  depends_on = [azuredevops_git_repository_branch.initial_branch]
  #for_each            = toset(local.environments)
  count               = length(toset(local.environments))
  repository_id       = azuredevops_git_repository.tf_repo.id
  file                = "vars-${local.environments[count.index]}.tfvars"
  content             = data.template_file.variables-vends[count.index].rendered
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch.name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = false
}

resource "azuredevops_git_repository_file" "vend-modules" {
  depends_on     = [azuredevops_git_repository_branch.initial_branch]
  for_each       = toset([for x in fileset(path.module, "/../modules/**") : x if strcontains(x, ".tpl") == false])
  repository_id  = azuredevops_git_repository.tf_repo.id
  file           = replace(each.value, "../", "")
  content        = file(each.value)
  branch         = "refs/heads/${azuredevops_git_repository_branch.initial_branch.name}"
  commit_message = "Initial setup of vending for ${local.workload_sanity}"
}

resource "azuredevops_git_repository_file" "vend-files" {
  depends_on          = [azuredevops_git_repository_branch.initial_branch]
  for_each            = toset([for x in fileset(path.module, "/templates/vend/**") : x if strcontains(x, "tfvars.tpl") == false && endswith(x,"data-elz.tf.tpl") == false && endswith(x,"data-base.tf.tpl") == false && endswith(x,"vend-terraform.yml.tpl") == false])
  repository_id       = azuredevops_git_repository.tf_repo.id
  file                = replace(each.value, "templates/vend/", "")
  content             = file(each.value)
  branch              = "refs/heads/${azuredevops_git_repository_branch.initial_branch.name}"
  commit_message      = "Initial setup of vending for ${local.workload_sanity}"
  overwrite_on_create = strcontains(each.value, "README.md") ? true : false
}

data "azuredevops_serviceendpoint_azurerm" "serviceendpoint" {
  depends_on            = [azuredevops_git_repository_branch.initial_branch]
  project_id            = data.azuredevops_project.project.id
  service_endpoint_name = var.ADO_SERVICECONNECTION
}

data "azuredevops_agent_queue" "pool" {
  depends_on = [azuredevops_git_repository_branch.initial_branch]
  project_id = data.azuredevops_project.project.id
  name       = var.ADO_POOL
}

resource "azuredevops_build_definition" "pipeline" {
  depends_on = [azuredevops_git_repository_branch.initial_branch]
  project_id = data.azuredevops_project.project.id
  name       = "vend-${local.workload_sanity}"
  path       = "\\"

  ci_trigger {
    use_yaml = true
  }

  repository {
    repo_type   = "TfsGit"
    repo_id     = azuredevops_git_repository.tf_repo.id
    branch_name = azuredevops_git_repository.tf_repo.default_branch
    yml_path    = "/pipelines/vend-terraform.yml"
  }
}

// Permit the validate pipeline access to service connection
resource "azuredevops_pipeline_authorization" "validate_pipeline_auth_sc" {
  project_id  = data.azuredevops_project.project.id
  resource_id = data.azuredevops_serviceendpoint_azurerm.serviceendpoint.id
  pipeline_id = azuredevops_build_definition.pipeline.id
  type        = "endpoint"
}


// Permit the validate pipeline access to service connection
resource "azuredevops_pipeline_authorization" "validate_pipeline_auth_repo" {
  project_id  = data.azuredevops_project.project.id
  resource_id = azuredevops_git_repository.tf_repo.id
  pipeline_id = azuredevops_build_definition.pipeline.id
  type        = "repository"
}

// Permit the validate pipeline access to the vending build pool
resource "azuredevops_pipeline_authorization" "validate_pipeline_auth_queue" {
  project_id  = data.azuredevops_project.project.id
  resource_id = data.azuredevops_agent_queue.pool.id
  pipeline_id = azuredevops_build_definition.pipeline.id
  type        = "queue"
}

resource "azuredevops_branch_policy_build_validation" "validate_policy" {
  project_id = data.azuredevops_project.project.id

  enabled  = true
  blocking = true

  settings {
    display_name        = "Terraform Validation Policy"
    build_definition_id = azuredevops_build_definition.pipeline.id
    valid_duration      = 720
    filename_patterns = [
      "*.tf"
    ]

    scope {
      repository_id  = azuredevops_git_repository.tf_repo.id
      repository_ref = azuredevops_git_repository.tf_repo.default_branch
      match_type     = "Exact"
    }
  }
}
