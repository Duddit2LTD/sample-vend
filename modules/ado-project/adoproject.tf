data "azuredevops_client_config" "ado_client" {}

resource "azuredevops_project" "ado_project" {
  name               = var.ado_project_name
  description        = var.ado_project_description
  visibility         = "private"
  version_control    = "Git"
  work_item_template = "Scrum"

}

/*
data "azuredevops_users" "build_service_account" {
  depends_on = [ azuredevops_project.ado_project ]
  subject_types = ["svc"]
}

locals {
  principal = [for x in data.azuredevops_users.build_service_account.users : x if lower(x.display_name) == lower("${var.ado_parent_project_name} Build Service (${basename(trim(data.azuredevops_client_config.ado_client.organization_url,"/"))})")][0].descriptor
}

resource "azuredevops_git_permissions" "git-permissions" {
  depends_on = [ azuredevops_project.ado_project ]
  project_id = azuredevops_project.ado_project.id
  principal  = local.principal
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
  }
}
*/

resource "azuredevops_project_features" "ado_features" {
  project_id = azuredevops_project.ado_project.id
  features = {
    "boards"       = "enabled"
    "repositories" = "enabled"
    "pipelines"    = "enabled"
    "testplans"    = "enabled"
    "artifacts"    = "enabled"
  }
}

resource "azuredevops_repository_policy_reserved_names" "reserved_names" {
  project_id = azuredevops_project.ado_project.id
  enabled    = true
  blocking   = true
}

resource "azuredevops_repository_policy_max_path_length" "max_path" {
  project_id      = azuredevops_project.ado_project.id
  enabled         = true
  blocking        = true
  max_path_length = 500
}

resource "azuredevops_repository_policy_max_file_size" "max_file_size" {
  project_id    = azuredevops_project.ado_project.id
  enabled       = true
  blocking      = true
  max_file_size = 100
}

resource "azuredevops_repository_policy_case_enforcement" "case_enforcement" {
  project_id              = azuredevops_project.ado_project.id
  enabled                 = true
  blocking                = true
  enforce_consistent_case = true
}

resource "azuredevops_branch_policy_min_reviewers" "branch_review_policy" {
  project_id = azuredevops_project.ado_project.id

  enabled  = true
  blocking = true

  settings {
    reviewer_count                         = 2
    submitter_can_vote                     = true
    last_pusher_cannot_approve             = false
    allow_completion_with_rejects_or_waits = false
    on_push_reset_all_votes                = true

    scope {
      repository_id  = null # All repositories in the project
      repository_ref = "refs/heads/main"
      match_type     = "Exact"
    }

    scope {
      match_type = "DefaultBranch"
    }
  }
}


