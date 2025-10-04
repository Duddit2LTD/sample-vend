# Definition of the workload (or group of workloads)
variable "WORKLOAD" {
  type        = string
  description = "Specify the workload name for the vending components and initial repo setup"
}
variable "ARCHETYPE" {
  type        = string
  description = "Specify the workload archetype for the vending components and initial repo setup"
}
variable "ENVIRONMENTLIST" {
  type        = string
  description = "A comma seperated list of environments included in this workload"
}
variable "SUBTYPES" {
  type        = string
  description = "A comma seperated list of subtypes (dev,prod)"
}
variable "REGIONS" {
  type        = string
  description = "A comma seperated list of regions for each environment"
}
variable "PAIRS" {
  type        = string
  description = "A comma seperated list of whether each region is paired for each environment"  
}
variable "SUBNETS" {
  type        = string
  description = "A comma seperated list of subnets for each environment"
}

variable "TARGET_PROJECT" {
  type        = string
  description = "The target project for the vending components"
}
variable "TARGET_REPO" {
  type        = string
  description = "The target repo for the vending components"
}

variable "SUBSCRIPTION_ID" {
  type        = string
  description = "The subscription id for the cicd workload"  
}
variable "STORAGE_ACCOUNT" {
  type        = string
  description = "The storage account for the master state"
}
variable "STORAGE_ACCOUNT_RESOURCE_GROUP" {
  type        = string
  description = "The storage account for the master state"
}
variable "STORAGE_CONTAINER" {
  type        = string
  description = "The storage account container for the master state"  
}
variable "STORAGE_STATE_FILE" {
  type        = string
  description = "The storage account file for the master state"  
}

