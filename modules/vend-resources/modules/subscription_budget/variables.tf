variable "location" {
  description = "Location to deploy the virtual network spoke into."
  type = string
}
variable "name_prefix" {
  description = "The name prefix for this workload"
  type = string
}
variable "monthly_consumption" {
  description = "Provide the monthly consumption maximum budget for this subscription in your currency units"
  type = number
  default = 100
}
variable "alert_group_id" {
  description = "Provide the id of the alert group to send monthly consumption budget alerts to"
  type = string
  default = null
}