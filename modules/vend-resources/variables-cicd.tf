# CICD Agent Variables

variable "cicd_agent_enabled" {
  description = "Should Azure Devops cicd agent and storage area be vended / amended."
  type = bool 
  default = true
}
variable "cicd_agent_adminuser" {
  description = "Administrative username for cicd agent"
  type = string
}
variable "cicd_agent_sku" {
  description = "The virtual machine sku to utilise for the cicd agent"
  type        = string
  default     = "Standard_B2ms"
}
variable "cicd_agent_os" {
  description = "OS for CICD agent, Linux or Windows"
  type = string
  default = "Linux"
  validation {
    condition = var.cicd_agent_os == "Linux" || var.cicd_agent_os == "Windows"
    error_message = "The cicd_agent_os must be either Linux or Windows"
  }      
}
variable "cicd_agent_asgs" {
  description = "List of asgs to be assigned to the cicd agent if required"
  type = list(string)
  default = []
}
variable "cicd_agent_image_id" {
  description = "Image id to be utilised for CICD agent, can leverage pre-existing images from gallery locations"
  type = string
  default = null
}
variable "cicd_agent_image_reference" {
  description ="Specify the image reference to use for the CICD agent, should be null if supplying an image id"
  type = object(
    {
      publisher = string
      offer     = string
      sku       = string
      version   = string
    }
  )
  default = {
    publisher = "canonical"
    offer = "0001-com-ubuntu-server-jammy"
    sku = "22_04-lts-gen2"
    version = "latest"
  }  
}
variable "cicd_agent_setup_cmd" {
  description = "Specify a custom cicd agent setup script, which is included in the binaries folders as part of this deployment."
  type = bool
  default = null 
}
variable "cicd_agent_setup_blobs" {
  description = "Provide the list of blobs uploaded into the primary storage account for secondary subs"
  type = list(string)
  default = []
}
variable "cicd_enable_appdev" {
  type = bool
  description = "Allow application developer role for CICD agent to facilitate app registration creation and management.  High security environments will default to off and central control of application registrations."
  default = true
}
variable "cicd_enable_appdev_reader" {
  type = bool
  description = "Allow application reader role for CICD agent to facilitate access to read other application configurations.  High security environments will default to off and central control of application registrations."
  default = false
}
variable "paired_storage_account" {
  description = "Internal variable used to create region paired subscriptions."
  type = string 
  default = false
}
variable "paired_storage_account_id" {
  description = "Internal variable used to create region paired subscriptions."
  type = string 
  default = null
}
variable "paired_storage_account_name" {
  description = "Internal variable used to create region paired subscriptions."
  type = string 
  default = null
}
