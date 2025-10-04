variable "ado_project_id" {
  type    = string
  description = "Provide the id for the ado project"
  default = null
}

# Repo
variable "repo_name" {
  description = "The name of an existing repo or new repo to be created"
  type = string
}
