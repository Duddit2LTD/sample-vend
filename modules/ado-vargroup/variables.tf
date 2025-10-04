variable "ado_url" {
  type = string
  sensitive = true
  description = "Provide the url for the ado org, required to check for var group existence"
}

variable "ado_pat" {
  type = string
  sensitive = true
  description = "Provide the pat / bearer token for the ado api, required to check for var group existence"
}

variable "ado_project_id" {
  type    = string
  description = "Provide the id for the ado project"
  default = null
}

variable "name" {
  type = string
  description = "Provide the name for the variable group being created, or the name of an existing var group to return its reference"
}

variable "description" {
  type = string
  description = "Provide the description for the variable group being created"
}

variable "variables"{
  description = "A collection of global variables to be stored within the master variable group"
  type = map(object(
    {
      value                               = string
    }
  ))
  default = {}
}

variable "secrets"{
  description = "A collection of global variables to be stored within the master variable group"
  type = map(object(
    {
      value                               = string
    }
  ))
  default = {}
}