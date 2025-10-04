variable "ADO_URL" {
  type = string
}
variable "ADO_PAT" {
  type      = string
  sensitive = true
  default   = null
}
variable "ADO_PROJECT" {
  type = string
}
variable "ADO_SERVICECONNECTION" {
  type = string
}
variable "ADO_POOL" {
  type = string
}