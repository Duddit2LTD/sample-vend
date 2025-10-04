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
  description = "The name of the Azure Devops Project to utilise, if the project does not exist, the platform will create a new project and rig it appropriately"
  type    = string
}
variable "ADO_REPO" {
  description = "The name of the repository to create and populate, defaults to 'platform-workload_name'"
  type = string
}
