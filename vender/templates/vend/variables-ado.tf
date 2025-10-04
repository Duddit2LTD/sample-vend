variable "ADO_URL" {
  description = "The Azure Devops URL for the organisation (required)"
  type    = string
}
variable "ADO_PAT" {
  description = "A PAT key to use for authorization, for development, if az cli is available, the token will be generated automatically, during pipeline operation the pat key is provided by the pipeline permissions"
  type      = string
  sensitive = true
  default = null
}
variable "ADO_PROJECT" {
  description = "The current ADO project being utilised, this will be used by default, to target or create a different project, use target_ado_project_name"
  type    = string
}
variable "ADO_PIPELINE" {
  description = "The current pipeline being run, this will be used to provide access where needed for automation, new pipelines will be created seperately."
  type = string
  default = ""
}
variable "ADO_REPO" {
  description = "The current Repo being utilised for this operation, this will be used by default, to target or create a different repo, use target_ado_repo_name"
  type = string
}


variable "ado_target_project_name" {
  type = string
  description = "Specify the ADO project name to be utilised as the target for configuration, can exist or will be created"
  default = null
}
variable "ado_target_repo_name" {
  type = string
  description = "Specify the ADO repo name to be utilised or created as the target for the configuration, can exist or will be created."
  default = null
}
variable "ado_target_project_description" {
  type = string
  description = "The description for the ADO project"
  default = ""
}
variable "ado_target_project_template" {
  type = string
  description = "The template to be used for the ADO boards configuration, this must exist within your ADO tenant."
  default = "Scrum"
}
variable "ado_target_project_admins" {
  type = list(string)
  description = "The users to be added as admins to the ADO project"
  default = []
}
variable "ado_target_project_teams" {
  type = map(object(
    {
      description          = string
      members              = list(string)
      account_license_type = string
      licensing_source     = string
    }
  ))
  description = "The teams to be added to the ADO project"
  default = null
}
