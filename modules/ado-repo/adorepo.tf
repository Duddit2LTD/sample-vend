data "azuredevops_client_config" "ado" {}

// Construct the requested repo, and install the relevant code and rig a pipeline against it.
resource "azuredevops_git_repository" "tf_repo" {
  # checkov:skip=CKV2_ADO_1: Policies are defined at project level
  project_id     = var.ado_project_id
  name           = var.repo_name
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

