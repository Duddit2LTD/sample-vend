variable "ado_project_id" {
  type    = string
  description = "Provide the id for the ado project"
}
variable "ado_project_name" {
  type    = string
  description = "Provide the name for the ado project"
}


# Workload identity 
variable "subscription_id" {
  description = "Supply the subscription id of the subscription"
  type        = string
  default     = null
}
variable "subscription_name" {
  description = "Supply the subscription name of the subscription"
  type        = string
  default     = null
}
variable "workload_name" {
  description = "Supply the name of the workload"
  type        = string
}
variable "environment_name" {
  description = "Supply the name of the environment"
  type        = string
}
variable "resource_group" {
  description = "Provide the resource group for the components"
  type        = string
  default     = null
}
variable "client_id" {
  description = "Provide the client id for the federated identity"
  type        = string
  default     = null
}
variable "umi_id" {
  description = "Provide the umi id for the federated identity"
  type        = string
  default     = null
}

# Build agent
variable "setup_pool" {
  description = "Setup an agent pool"
  type        = bool
  default     = false
}
variable "vmss_id" {
  description = "Provide the vmss id for the build agents"
  type        = string
  default     = null
}
variable "min_agents" {
  description = "The minimum number of agents to have on standby"
  type        = number
  default     = 0
}
variable "max_agents" {
  description = "The maximum number of agents for parallel deployments"
  type        = number
  default     = 1
}
variable "timeout_agents" {
  description = "The number of minutes to hold agents when idle"
  type        = number
  default     = 5
}
variable "recycle_agents" {
  description = "Should agents be recycled after each use (high security configuration)"
  type        = bool
  default     = false
}

