data "azuredevops_client_config" "ado" {}

data "azuredevops_project" "project" {
  project_id = var.ado_project_id
}

resource "azuredevops_variable_group" "ado-vargroup" {
  project_id   = data.azuredevops_project.project.id
  name = var.name
  description = var.description
  allow_access = false

  # Needed to bypass terraform needing a variable section (it can't cope with just the dynamic)
  variable {
    name = "updated"
    value = timestamp()
  }

  dynamic "variable" {
    for_each = var.variables
    iterator = v
    content {
      name = v.key
      value = v.value.value
    }
  }

  dynamic "variable" {
    for_each = var.secrets
    iterator = v
    content {
      name = v.key
      secret_value = v.value.value 
      is_secret = true
    }
  }  
}

locals {
  vargroupid = azuredevops_variable_group.ado-vargroup.id
}